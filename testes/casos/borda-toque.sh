topo(){ echo "for (const w of workspace.stackingOrder.slice()) if (w.caption.startsWith('$1')) workspace.raiseWindow(w);" > $S/t.js; js $S/t.js; }
por '{J1:[0,0,800,900],J2:[800,0,800,900],J3:[600,300,500,300]}'; topo J3; sleep .4
ir 800 100; { echo "m 800 420"; echo "s 200"; echo d; echo "s 40"; echo u; echo "s 300"; } | $M; F t3; v "8 J3 cobre a linha: nao acende"
por '{J1:[300,300,500,400],J2:[800,0,800,900]}'; topo J1
T(){ { echo "t $1 $2"; echo "s 120"; for i in 1 2 3 4 5 6 7 8; do echo "v $(($1+($3-$1)*i/8)) $(($2+($4-$2)*i/8))"; echo "s 50"; done; echo "s 200"; echo l; echo "s 700"; } | $M; }
T 550 312 560 330; por '{J1:[0,0,800,900],J2:[800,0,800,900]}'; echo "workspace.activeWindow=workspace.stackingOrder.find(w=>w.caption.startsWith('J1'))" > $S/t.js; js $S/t.js; echo "workspace.activeWindow=workspace.stackingOrder.find(w=>w.caption.startsWith('J2'))" > $S/t.js; js $S/t.js; sleep .6
T 803 450 603 450; F t1; v "9 dedo: 0..600 | 600..1600"
sleep .4; { echo "t 602 450"; echo "s 50"; echo l; echo "s 90"; echo "t 602 450"; echo "s 50"; echo l; echo "s 500"; } | $M; F t2; { echo "t 500 450"; echo "s 60"; echo l; echo "s 500"; } | $M; v "10 dedo: trocar lados"
