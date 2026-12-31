Z2='{J1:[0,0,800,900],J2:[800,0,800,900]}'; Z3='{J1:[0,0,960,900],J2:[960,0,640,450],J3:[960,450,640,450]}'
ir(){ { echo "m $(($1-60)) $2"; echo "s 100"; echo "m $1 $2"; echo "s 150"; echo "m $1 $(($2+1))"; echo "s 200"; } | $M; }
dois(){ { echo d; echo "s 40"; echo u; echo "s 90"; echo d; echo "s 40"; echo u; echo "s 500"; } | $M; }
cl(){ { echo "m $1 $2"; echo "s 200"; echo "m $(($1+1)) $2"; echo "s 100"; echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
por "$Z2"; ir 800 450; { echo d; echo "s 250"; } | $M; F b1; echo u | $M; sleep .3; v "1 so clicou: nada muda"; sleep 1.2
um(){ { echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
to(){ { echo "t $1 $2"; echo "s 60"; echo l; echo "s ${3:-450}"; } | $M; }
T(){ { echo "t $1 $2"; echo "s 120"; for i in 1 2 3 4 5 6 7 8; do echo "v $(($1+($3-$1)*i/8)) $(($2+($4-$2)*i/8))"; echo "s 50"; done; echo "s 200"; [ -n "$5" ] && python3 $S/foto.py $S/$5.png >&2; echo l; echo "s 700"; } | $M; }
at(){ echo "workspace.activeWindow=workspace.stackingOrder.find(w=>w.caption.startsWith('$1'))" > $S/t.js; js $S/t.js; }
python3 $S/modo.py '{}'
por "$Z3"; ir 960 100; sleep .3; F l1; ir 1200 450; sleep .3; F l2
{ echo "m 300 300"; echo "s 700"; } | $M; F l3
{ for x in 700 760 820 880 940 1000 1060 1120; do echo "m $x 200"; echo "s 16"; done; echo "s 20"; } | $M; F l4
por '{J1:[300,300,500,400],J2:[800,0,800,900]}'; at J1; T 550 312 560 330
por "$Z2"; at J1; sleep .2; at J2; sleep .7
to 802 200; F m1; v "1 dedo fora do centro: so acende"
to 802 450; F m2; to 800 370 700; v "2 dedo no centro abriu; trocar lados: J1 800 J2 0"
at J1; sleep .7; T 802 450 602 450; F m3; v "3 dedo segurou no pegador e arrastou: 0..600, sem painel"
at J2; sleep .7; to 603 450; F m4; v "4 toque unico no centro abre"
