Z2='{J1:[0,0,800,900],J2:[800,0,800,900]}'; Z3='{J1:[0,0,960,900],J2:[960,0,640,450],J3:[960,450,640,450]}'
ir(){ { echo "m $(($1-60)) $2"; echo "s 100"; echo "m $1 $2"; echo "s 150"; echo "m $1 $(($2+1))"; echo "s 200"; } | $M; }
dois(){ { echo d; echo "s 40"; echo u; echo "s 90"; echo d; echo "s 40"; echo u; echo "s 500"; } | $M; }
cl(){ { echo "m $1 $2"; echo "s 200"; echo "m $(($1+1)) $2"; echo "s 100"; echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
por "$Z2"; ir 800 450; { echo d; echo "s 250"; } | $M; F b1; echo u | $M; sleep .3; v "1 so clicou: nada muda"; sleep 1.2
Q='{J1:[0,0,900,400],J2:[900,0,700,400],J3:[0,400,900,500],J4:[900,400,700,500]}'
python3 $S/modo.py '{}'; por "$Z2"; ir 800 450; dois; F h1; cl 800 370; v "trocar lados"
python3 $S/modo.py '{"air":60,"frame":"#3daee9","rim":2,"glass":60}'; por "$Q"; ir 900 200; dois; F h2; cl 200 600
python3 $S/modo.py '{}'; por "$Q"; ir 900 400; dois; F h3; cl 750 400; v "cruz lados: J2/J4 a esquerda"
