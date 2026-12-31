Z2='{J1:[0,0,800,900],J2:[800,0,800,900]}'; Z3='{J1:[0,0,960,900],J2:[960,0,640,450],J3:[960,450,640,450]}'
ir(){ { echo "m $(($1-60)) $2"; echo "s 100"; echo "m $1 $2"; echo "s 150"; echo "m $1 $(($2+1))"; echo "s 200"; } | $M; }
dois(){ { echo d; echo "s 40"; echo u; echo "s 90"; echo d; echo "s 40"; echo u; echo "s 500"; } | $M; }
cl(){ { echo "m $1 $2"; echo "s 200"; echo "m $(($1+1)) $2"; echo "s 100"; echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
por "$Z2"; ir 800 450; { echo d; echo "s 250"; } | $M; F b1; echo u | $M; sleep .3; v "1 so clicou: nada muda"; sleep 1.2
Q='{J1:[0,0,900,400],J2:[900,0,700,400],J3:[0,400,900,500],J4:[900,400,700,500]}'
C="800 400"
por "$Z2"; ir 800 450; dois; F c1; cl 800 370; v "1 borda em pe, trocar lados com 800/800: J2 esq, J1 dir"
ir 800 450; dois; cl 800 530; v "2 girar: J2 cima J1 baixo"
ir 800 450; dois; F c2; cl 670 450; v "3 borda deitada, trocar cima e baixo: J1 cima J2 baixo"
por "$Q"; ir 900 200; dois; F c3; cl 900 120; v "4 so o par de cima troca: J2 0,0,900,400 J1 900,0,700,400"
por "$Q"; ir 900 400; dois; F c4; cl 750 400; v "5 cruz lados: J2/J4 0..700, J1/J3 700.."
por "$Q"; ir 900 400; dois; cl 900 400; v "6 cruz cima e baixo: J3/J4 y0 h500, J1/J2 y500"
por "$Q"; ir 900 400; dois; cl 1050 400; v "7 cruz diagonal: J4 0,0,700,500 J3 700,0 J2 0,500 J1 700,500"
por "$Q"; ir 900 400; { echo d; for i in 1 2 3 4 5; do echo "m $((900-40*i)) $((400+20*i))"; echo "s 40"; done; echo "s 200"; } | $M; F c5; echo u | $M; sleep .5; v "8 arrastar o cruzamento: 700 e 500"
