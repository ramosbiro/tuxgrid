Z2='{J1:[0,0,800,900],J2:[800,0,800,900]}'; Z3='{J1:[0,0,960,900],J2:[960,0,640,450],J3:[960,450,640,450]}'
ir(){ { echo "m $(($1-60)) $2"; echo "s 100"; echo "m $1 $2"; echo "s 150"; echo "m $1 $(($2+1))"; echo "s 200"; } | $M; }
dois(){ { echo d; echo "s 40"; echo u; echo "s 90"; echo d; echo "s 40"; echo u; echo "s 500"; } | $M; }
cl(){ { echo "m $1 $2"; echo "s 200"; echo "m $(($1+1)) $2"; echo "s 100"; echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
por "$Z2"; ir 800 450; { echo d; echo "s 250"; } | $M; F b1; echo u | $M; sleep .3; v "1 so clicou: nada muda"; sleep 1.2
: > $S/cl.log   # as janelas de teste anotam aqui cada pedido de fechar
Q='{J1:[0,0,900,400],J2:[900,0,700,400],J3:[0,400,900,500],J4:[900,400,700,500]}'
n(){ wc -l < $S/cl.log; }
malha(){ echo "MALHA $1 (F = fechou; . = nao)"; for y in 3 5 7 9 12 15 18 23 28; do l=""; for x in -3 -5 -7 -9 -12 -15 -18 -24 -30; do a=$(n); $1 $x $y; [ $(n) -gt $a ] && l="$l F" || l="$l ."; done; printf 'y+%-3s %s\n' $y "$l"; done; echo "x:    -3 -5 -7 -9 -12 -15 -18 -24 -30"; }
seco(){ { echo "m 300 700"; echo "s 60"; echo "m $((900+$1)) $((400+$2))"; echo "s 90"; echo d; echo "s 50"; echo u; echo "s 100"; } | $M; }
vivo(){ { echo "m 900 340"; echo "s 60"; echo "m 900 386"; echo "s 170"; echo "m $((900+$1/2)) $((400+$2/2))"; echo "s 12"; echo "m $((900+$1)) $((400+$2))"; echo "s 25"; echo d; echo "s 25"; echo u; echo "s 60"; echo "m 300 700"; echo "s 20"; echo d; echo "s 20"; echo u; echo "s 60"; } | $M; }
dedo(){ { echo "t $((900+$1)) $((400+$2))"; echo "s 40"; echo l; echo "s 80"; echo "t 300 700"; echo "s 30"; echo l; echo "s 60"; } | $M; }
at(){ echo "workspace.activeWindow=workspace.stackingOrder.find(w=>w.caption.startsWith('$1'))" > $S/t.js; js $S/t.js; }
T(){ { echo "t $1 $2"; echo "s 120"; for i in 1 2 3 4 5 6 7 8; do echo "v $(($1+($3-$1)*i/8)) $(($2+($4-$2)*i/8))"; echo "s 50"; done; echo "s 200"; echo l; echo "s 700"; } | $M; }
echo 'for (const w of workspace.stackingOrder) if (w.caption.startsWith("J3")) print("VER J3 minimizada="+w.minimized+" "+[w.frameGeometry.x,w.frameGeometry.y,w.frameGeometry.width,w.frameGeometry.height].join(","));' > $S/est.js
est(){ echo "CASO $1"; js $S/est.js; }
# acende a estrela e vai ate o ponto andando
anda(){ { echo "m 900 340"; echo "s 60"; echo "m 900 386"; echo "s 200"; for i in 1 2 3 4 5 6 7 8; do echo "m $((900+$1*i/8)) $((386+($2+14)*i/8))"; echo "s 15"; done; echo "s 80"; echo d; echo "s 60"; echo u; echo "s 500"; } | $M; }
A(){ a=$(n); anda $1 $2; [ $(n) -gt $a ] && printf ' F' || { printf ' .'; { echo "m 300 700"; echo "s 40"; echo d; echo "s 30"; echo u; echo "s 80"; } | $M; }; }
python3 $S/modo.py '{}'; por "$Q"; at J3; sleep .5
anda -78 18; est "minimizar"; por "$Q"; at J3; sleep .5; anda -48 18; est "maximizar"; por "$Q"; at J3; sleep .5
canto(){ for y in 4 6 8 11; do for x in -5 -7 -10 -14; do A $x $y; done; echo "   y+$y"; done; }
echo "CANTO com"; canto; echo fim
busctl --user call org.kde.KWin /Scripting org.kde.kwin.Scripting unloadScript s tuxgrid; sleep .5; echo "CANTO sem"; canto; echo fim
