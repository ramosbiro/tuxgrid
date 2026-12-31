Z2='{J1:[0,0,800,900],J2:[800,0,800,900]}'; Z3='{J1:[0,0,960,900],J2:[960,0,640,450],J3:[960,450,640,450]}'
ir(){ { echo "m $(($1-60)) $2"; echo "s 100"; echo "m $1 $2"; echo "s 150"; echo "m $1 $(($2+1))"; echo "s 200"; } | $M; }
dois(){ { echo d; echo "s 40"; echo u; echo "s 90"; echo d; echo "s 40"; echo u; echo "s 500"; } | $M; }
cl(){ { echo "m $1 $2"; echo "s 200"; echo "m $(($1+1)) $2"; echo "s 100"; echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
por "$Z2"; ir 800 450; { echo d; echo "s 250"; } | $M; F b1; echo u | $M; sleep .3; v "1 so clicou: nada muda"; sleep 1.2
um(){ { echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
Q='{J1:[0,0,900,400],J2:[900,0,700,400],J3:[0,400,900,500],J4:[900,400,700,500]}'
python3 $S/modo.py '{}'; por "$Z2"; ir 800 200; sleep .3; F k1
um; F k2; v "1 clique fora do pegador: nada abre, nada muda"
ir 800 450; sleep .3; um; F k3; cl 800 370; v "2 clique no pegador abriu; trocar lados: J1 800 J2 0"
ir 800 450; { echo d; for i in 1 2 3 4 5 6; do echo "m $((800-40*i)) 450"; echo "s 40"; done; echo "s 200"; } | $M; F k4; echo u | $M; sleep .5; v "3 arrastou pelo pegador: linha em 560, sem painel"; F k5
por "$Q"; ir 500 400; sleep .3; F k6; ir 450 400; um; cl 450 400; v "4 pegador deitado abriu (clicou no meio dele)"
{ echo "m 200 700"; echo "s 700"; } | $M; F k7
por "$Q"; ir 900 400; sleep .3; F k8; um; cl 750 400; v "5 cruz lados: J2/J4 0..700"
