"""Gera ps4disasm/plus/batalha_arte.inc (barras e glifos das cartas). Rodar na raiz do repositorio."""
import sys
def tile(rows,mp):
    out=[]
    for r in rows:
        r=(r+"........")[:8]
        out.append("$"+"".join("%X"%mp[c] for c in r))
    return "\tdc.l\t"+", ".join(out)
o=["; Gerado: barras (HP 1-4, TP 1-4, vazia), borda de destaque. Cores da linha 3 da paleta."]
def barra(n,c):
    f="%X"%c*(2*n)+"1"*(8-2*n)
    return "\tdc.l\t"+", ".join(["$EEEEEEEE"]*2+["$"+f]*4+["$EEEEEEEE"]*2)
o.append("PB_ArteBarras:")
for c in (7,10):
    for n in (1,2,3,4): o.append(barra(n,c))
o.append(barra(0,1))
o.append("\tdc.l\t$EEEEEEEE, $BBBBBBBB, $BBBBBBBB, $BBBBBBBB, $22222222, $EEEEEEEE, $EEEEEEEE, $EEEEEEEE")
M={'.':14,'W':15,'g':2,'d':3,'y':11,'r':13,'c':10,'b':9,'o':5,'p':12,'G':7,'k':1}
ic=[
("espada",["......WW",".....WWg","....WWg.","y..WWg..",".yWWg...","..yy....",".o.y....","o......."]),
("magia",["...y....","...y....","..yWy...","yyWWWyy.","..yWy...","...y..y.","...y....","......y."]),
("bolsa",["..oooo..","...oo...","..yyyy..",".yyWyyy.",".yWyyyy.",".yyyyyy.",".yyyyyy.","..yyyy.."]),
("escudo",["bbbbbbb.","bccWccb.","bccWccb.","bWWWWWb.","bccWccb.",".bcWcb..","..bcb...","...b...."]),
("combo",["y.....c.","yy...cc.",".yy.cc..","..yWc...","..cWy...",".cc.yy..","cc...yy.","c.....y."]),
("veneno",["...p....","..ppp...","..pWp...",".ppppp..","pWppppp.","ppppppp.",".ppppp..","..ppp..."]),
("paralisia",["...yyyy.","..yyy...",".yyy....","yyyyyy..","...yy...","..yy....",".yy.....",".y......"]),
("sono",["WWWWW...","...W....","..W.....",".WWWWW..","......WW","WWW...W.",".W...WW.","WWW....."]),
("caveira",[".WWWWW..","WWWWWWW.","WkkWkkW.","WkkWkkW.","WWWkWWW.",".WWWWW..",".WkWkW..","........"]),
("selo",["..rrr...",".r...r..","r...r.r.","r..r..r.","r.r...r.",".r...r..","..rrr...","........"]),
]
o.append("PB_ArteGlifos:")
for n,r in ic: o.append("\t; "+n); o.append(tile(r,M))
o.append("PB_ArteGlifosFim:")
open("ps4disasm/plus/batalha_arte.inc","w",newline="\n").write("\n".join(o)+"\n")
