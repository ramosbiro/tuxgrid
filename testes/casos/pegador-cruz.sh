Z2='{J1:[0,0,800,900],J2:[800,0,800,900]}'; Z3='{J1:[0,0,960,900],J2:[960,0,640,450],J3:[960,450,640,450]}'
ir(){ { echo "m $(($1-60)) $2"; echo "s 100"; echo "m $1 $2"; echo "s 150"; echo "m $1 $(($2+1))"; echo "s 200"; } | $M; }
dois(){ { echo d; echo "s 40"; echo u; echo "s 90"; echo d; echo "s 40"; echo u; echo "s 500"; } | $M; }
cl(){ { echo "m $1 $2"; echo "s 200"; echo "m $(($1+1)) $2"; echo "s 100"; echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
por "$Z2"; ir 800 450; { echo d; echo "s 250"; } | $M; F b1; echo u | $M; sleep .3; v "1 so clicou: nada muda"; sleep 1.2
um(){ { echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
to(){ { echo "t $1 $2"; echo "s 60"; echo l; echo "s ${3:-450}"; } | $M; }
at(){ echo "workspace.activeWindow=workspace.stackingOrder.find(w=>w.caption.startsWith('$1'))" > $S/t.js; js $S/t.js; }
T(){ { echo "t $1 $2"; echo "s 120"; for i in 1 2 3 4 5 6 7 8; do echo "v $(($1+($3-$1)*i/8)) $(($2+($4-$2)*i/8))"; echo "s 50"; done; echo "s 200"; echo l; echo "s 700"; } | $M; }
Q='{J1:[0,0,900,400],J2:[900,0,700,400],J3:[0,400,900,500],J4:[900,400,700,500]}'
S6='{J1:[0,0,500,450],J2:[500,0,600,450],J3:[1100,0,500,450],J4:[0,450,500,450],J5:[500,450,600,450],J6:[1100,450,500,450]}'
python3 $S/modo.py '{}'; por "$Q"; ir 900 150; sleep .3; F k1
{ for y in 180 220 260 300 340 370 388 390; do echo "m 900 $y"; echo "s 40"; done; echo "s 300"; } | $M; F k2; um; cl 750 400; v "1 desceu pela borda ate o botao redondo e trocou os lados: J2/J4 0..700"
por "$S6"; ir 650 450; sleep .3; F k3; { echo d; for i in 1 2 3 4 5; do echo "m 650 $((450-20*i))"; echo "s 40"; done; echo "s 200"; } | $M; F k4; echo u | $M; sleep .5; v "2 linha do meio em 350"
por '{J1:[300,300,500,400],J2:[800,0,800,900]}'; at J1; T 550 312 560 330
por "$S6"; at J1; sleep .3; at J2; sleep .8; F k5; to 500 450; F k6; cl 350 450; v "3 dedo no cruzamento, trocar lados: J2 e J5 0..600"
por '{J1:[300,300,500,400],J2:[800,0,800,900]}'; at J1; T 550 312 560 330; por "$Z2"; at J1; sleep .3; at J2; sleep .8; F k7; to 802 200; F k8; sleep 2.6; F k9; to 802 450; cl 800 370; v "4 dedo com 2 janelas: trocou"
