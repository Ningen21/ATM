from pathlib import Path
import re, hashlib
if not __debug__:
 raise SystemExit("Jalankan tanpa -O untuk mengaktifkan pemeriksaan.")
a=Path(__file__).resolve().parents[1]
v=a/'tb/atm_core.vcd'
raw=v.read_text()
pairs=[x.split('_') for x in (a/'tb/vectors.hex').read_text().splitlines()]
vals={};rows=[];log=['Pemeriksaan ulang waveform Icarus Verilog dari arsip atm-asic.7z','Data dari tb/atm_core.vcd dan tb/vectors.hex. Ini hasil pembacaan VCD, bukan salinan konsol simulator.','Keputusan PASS mengikuti atm_core_tb.sv untuk state dan saldo. Motor dan lock dicatat terpisah.','']
for part in re.split(r'(?m)^#(?=\d+\s*$)',raw)[1:]:
 lines=part.splitlines();tm=int(lines[0])
 for line in lines[1:]:
  if line.startswith('b'):
   b,k=line[1:].split();vals[k]=b
  elif line and line[0] in '01zx': vals[line[1:]]=line[0]
 if tm!=16000+len(rows)*10000:continue
 i=len(rows);vec=pairs[i]
 state,motor,lock,bal,pc,fc=[int(vals[k],2) for k in '!"#$32']
 exs,exb=[int(x,16) for x in vec[-2:]]
 flags=''.join(vals[k] for k in ['.','(',',',"'",'&','-','*','+'])
 assert [int(flags,2),int(vals['0'],2),int(vals['1'],2),int(vals['/'],2)]==[int(x,16) for x in vec[:4]],(i,vec)
 assert state==exs and exb==bal and pc==i+1 and fc==0
 log.append(f'PASS vec[{i:02d}] t={tm//1000} ns state={state} bal={bal} expected=({exs},{exb}) motor={motor} lock={lock} pass_cnt={pc} fail_cnt={fc}')
 rows.append(f'{i}|{tm//1000}|{state}|{bal}|{motor} / {lock}|PASS')
assert len(rows)==22
log+=['','SUMMARY: PASS=22 FAIL=0','SHA256 atm_core.vcd '+hashlib.sha256(v.read_bytes()).hexdigest()]
print('\n'.join(log))

