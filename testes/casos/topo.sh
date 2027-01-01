v(){ echo "CASO $1"; js $S/ver.js; }
at(){ echo "workspace.activeWindow=workspace.stackingOrder.find(w=>w.caption.startsWith('$1'))" > $S/t.js; js $S/t.js; }
# vai de x1,y1 ao painel e depois a x2,y2, com foto opcional antes de soltar
M1(){ { echo "m $1 $2"; echo "s 150"; echo d; echo "s 80"; for i in 1 2 3 4 5 6; do echo "m $(($1+(800-$1)*i/6)) $(($2+(85-$2)*i/6))"; echo "s 40"; done; echo "s 300"; for i in 1 2 3 4; do echo "m $((800+($3-800)*i/4)) $((85+($4-85)*i/4))"; echo "s 60"; done; echo "s 350"; } | $M; [ -n "$5" ] && python3 $S/foto.py $S/$5.png; { echo u; echo "s 500"; } | $M; }
T1(){ { echo "t $1 $2"; echo "s 120"; for i in 1 2 3 4 5 6 7 8 9 10; do echo "v $(($1+(800-$1)*i/10)) $(($2+(72-$2)*i/10))"; echo "s 50"; done; echo "s 120"; echo "v 801 73"; echo "s 120"; for i in $(seq 40); do echo "v $((800+($3-800)*i/40)) $((72+($4-72)*i/40))"; echo "s 16"; done; echo "s 350"; [ -n "$5" ] && python3 $S/foto.py $S/$5.png >&2; echo l; echo "s 700"; } | $M; }
Z='{J1:[100,300,500,400],J2:[900,300,500,400]}'
m(){ echo $((119+98*$1+$2)); }
por "$Z"; at J1; M1 350 312 $(m 0 20) 85 g1; v "1 mouse no card: encaixa"; { echo "m 1500 850"; echo "s 100"; echo d; echo "s 50"; echo u; echo "s 200"; } | $M
por "$Z"; at J1; M1 350 312 800 14 g2; v "2 mouse saiu por cima: livre, 500x400 no topo"
por "$Z"; at J1; M1 350 312 800 45 g3; v "3 mouse na beirada do painel, fora dos cards: livre"
por "$Z"; at J1; T1 350 312 $(m 0 20) 72 g4; v "4 dedo no card: encaixa"; { echo "m 1500 850"; echo "s 100"; echo d; echo "s 50"; echo u; echo "s 200"; } | $M
por "$Z"; at J1; T1 350 312 800 14 g5; v "5 dedo saiu por cima: livre, 500x400 no topo"
por "$Z"; at J1; T1 350 312 800 300; v "6 dedo voltou para baixo: livre 500x400"
por "$Z"; at J1; T1 350 312 420 14; v "7 dedo saiu por cima e andou para a esquerda: livre 170,0,500,400"
por "$Z"; at J1; M1 350 312 $(m 6 44) 85; v "8 mouse em outro modelo: encaixa"
