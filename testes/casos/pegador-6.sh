Z2='{J1:[0,0,800,900],J2:[800,0,800,900]}'; Z3='{J1:[0,0,960,900],J2:[960,0,640,450],J3:[960,450,640,450]}'
ir(){ { echo "m $(($1-60)) $2"; echo "s 100"; echo "m $1 $2"; echo "s 150"; echo "m $1 $(($2+1))"; echo "s 200"; } | $M; }
dois(){ { echo d; echo "s 40"; echo u; echo "s 90"; echo d; echo "s 40"; echo u; echo "s 500"; } | $M; }
cl(){ { echo "m $1 $2"; echo "s 200"; echo "m $(($1+1)) $2"; echo "s 100"; echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
por "$Z2"; ir 800 450; { echo d; echo "s 250"; } | $M; F b1; echo u | $M; sleep .3; v "1 so clicou: nada muda"; sleep 1.2
um(){ { echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
S6='{J1:[0,0,500,450],J2:[500,0,600,450],J3:[1100,0,500,450],J4:[0,450,500,450],J5:[500,450,600,450],J6:[1100,450,500,450]}'
python3 $S/modo.py '{}'
por "$S6"; ir 500 450; sleep .3; F n1; um; F n2; cl 350 450; v "1 cruzamento da esquerda, lados: J2 e J5 0..600, J1 e J4 600..1100, J3 e J6 paradas"
por "$S6"; ir 1100 450; sleep .3; um; cl 1250 450; v "2 cruzamento da direita, diagonal entre J2 J3 J5 J6; J1 e J4 paradas"
por "$S6"; ir 500 225; sleep .3; F n3; um; cl 500 145; v "3 borda entre J1 e J2: so as duas trocam"
por "$S6"; ir 800 450; sleep .3; F n4; { echo d; for i in 1 2 3 4 5; do echo "m 800 $((450-20*i))"; echo "s 40"; done; echo "s 200"; } | $M; echo u | $M; sleep .5; v "4 arrastar a linha do meio: todas em 350"
