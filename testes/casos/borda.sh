export LANG=pt_BR.UTF-8
v(){ echo "CASO $1"; js $S/ver.js; }
F(){ python3 $S/foto.py $S/$1.png; }
Z2='{J1:[0,0,800,900],J2:[800,0,800,900]}'; Z3='{J1:[0,0,960,900],J2:[960,0,640,450],J3:[960,450,640,450]}'
ir(){ { echo "m $(($1-60)) $2"; echo "s 100"; echo "m $1 $2"; echo "s 150"; echo "m $1 $(($2+1))"; echo "s 200"; } | $M; }
dois(){ { echo d; echo "s 40"; echo u; echo "s 90"; echo d; echo "s 40"; echo u; echo "s 500"; } | $M; }
cl(){ { echo "m $1 $2"; echo "s 200"; echo "m $(($1+1)) $2"; echo "s 100"; echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
por "$Z2"; ir 800 450; { echo d; echo "s 250"; } | $M; F b1; echo u | $M; sleep .3; v "1 so clicou: nada muda"; sleep 1.2
ir 800 450; { echo d; for i in 1 2 3 4 5 6; do echo "m $((800-40*i)) 450"; echo "s 40"; done; echo "s 200"; } | $M; F b2; echo u | $M; sleep .5; v "2 arrastou: 0,0,560 | 560,0,1040"
ir 560 450; dois; F b3; v "3 menu aberto"
cl 460 450; v "4 trocar: J2 0..1040, J1 1040..1600"
ir 1040 450; dois; cl 1040 450; v "5 meio: 800/800"
ir 800 450; dois; cl 900 450; v "6 girar: J2 em cima 1600x450, J1 embaixo"; F b4
por "$Z3"; ir 960 300; dois; F b5; cl 860 300; v "7 trocar 1+2: J2 e J3 a esquerda 0..640, J1 640..1600"
