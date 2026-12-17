VALID_PIN = 0x1234
INIT_BAL = 1000

IDLE, AUTH, MENU, WITHDRAW, DEPOSIT, CHECK_BAL, FAILED, DISPENSE, UPDATE_BAL = range(9)

def step(st, bal, fails, inp):
    if inp["rst"]:
        return IDLE, INIT_BAL, 0
    if st == IDLE:
        return (AUTH if inp["card"] else IDLE), bal, 0
    if st == AUTH:
        if inp["cancel"]:
            return IDLE, bal, 0
        if inp["pin_sub"]:
            if inp["pin"] == VALID_PIN:
                return MENU, bal, 0
            if fails == 2:
                return FAILED, bal, 3
            return AUTH, bal, fails + 1
        return AUTH, bal, fails
    if st == MENU:
        if inp["cancel"]:
            return IDLE, bal, fails
        return {0: WITHDRAW, 1: DEPOSIT, 2: CHECK_BAL}.get(inp["act"], MENU), bal, fails
    if st == WITHDRAW:
        if inp["cancel"]:
            return MENU, bal, fails
        if bal >= inp["amt"]:
            return DISPENSE, (bal - inp["amt"]) & 0xFFFF, fails
        return FAILED, bal, fails
    if st == DEPOSIT:
        if inp["cancel"]:
            return MENU, bal, fails
        if inp["uang"]:
            return UPDATE_BAL, (bal + inp["amt"]) & 0xFFFF, fails
        return DEPOSIT, bal, fails
    if st in (CHECK_BAL, UPDATE_BAL):
        return (MENU if inp["back"] else st), bal, fails
    if st == FAILED:
        if fails == 3:
            return (IDLE, bal, 0) if inp["done"] else (FAILED, bal, 3)
        return (MENU if inp["restart"] else FAILED), bal, fails
    if st == DISPENSE:
        return (IDLE if inp["done"] else DISPENSE), bal, fails
    return IDLE, bal, fails

def blank(**kw):
    d = dict(rst=0, card=0, pin_sub=0, cancel=0, back=0, restart=0,
             done=0, uang=0, pin=0, act=0, amt=0)
    d.update(kw)
    return d

seq = [
    blank(rst=1),
    # Skenario 1: 3x salah PIN -> FAILED (lockout) -> done -> IDLE
    blank(card=1),
    blank(pin_sub=1, pin=0x1111),
    blank(pin_sub=1, pin=0x2222),
    blank(pin_sub=1, pin=0x3333),
    blank(done=1),
    # Skenario 2: Login benar -> WITHDRAW 200 -> DISPENSE -> IDLE
    blank(card=1),
    blank(pin_sub=1, pin=VALID_PIN),
    blank(act=0, amt=200),
    blank(amt=200),
    blank(done=1),
    # Skenario 3: Login -> WITHDRAW 5000 (> 800) -> FAILED -> restart -> MENU
    blank(card=1),
    blank(pin_sub=1, pin=VALID_PIN),
    blank(act=0, amt=5000),
    blank(amt=5000),
    blank(restart=1),
    # Skenario 4: DEPOSIT 300 -> UPDATE_BAL -> back -> MENU
    blank(act=1, amt=300),
    blank(uang=1, amt=300),
    blank(back=1),
    # Skenario 5: CHECK_BAL -> back -> MENU -> cancel -> IDLE
    blank(act=2),
    blank(back=1),
    blank(cancel=1),
]

st, bal, fails = IDLE, INIT_BAL, 0
with open("tb/vectors.hex", "w") as f:
    for v in seq:
        st, bal, fails = step(st, bal, fails, v)
        flags = (
            (v["rst"] << 7) | (v["card"] << 6) | (v["pin_sub"] << 5) |
            (v["cancel"] << 4) | (v["back"] << 3) | (v["restart"] << 2) |
            (v["done"] << 1) | v["uang"]
        )
        f.write(f"{flags:02x}_{v['act']:01x}_{v['pin']:04x}_{v['amt']:04x}_{st:01x}_{bal:04x}\n")
print(f"Total vektor ditulis: {len(seq)}")