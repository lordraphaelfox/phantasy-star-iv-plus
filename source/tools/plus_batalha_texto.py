"""Gera ps4disasm/plus/batalha_texto.asm (textos da interface de batalha) a partir da lista abaixo.
No texto em português: / agudo, ` grave, ^ circunflexo, ~ til, _ cedilha, antes da letra."""
from pathlib import Path
import espanhol_mod, letras
T = [
 ("Nada","",""),("A","A","A"),("B","B","B"),("C","C","C"),("X","X","X"),("Y","Y","Y"),("Z","Z","Z"),("START","START","START"),
 ("Setas","< >","< >"),("Vezes","x","x"),("TP","TP","TP"),("HP","HP","HP"),
 ("Atacar","Attack","Atacar"),("Defender","Defend","Defender"),("Voltar","Previous","Voltar"),
 ("Magias","Special","Especial"),("Combos","Combos","Combos"),("Itens","Items","Itens"),
 ("Grupo","Party","Grupo"),("Alvo","Target","Alvo"),("Opcoes","Weapons","Armas"),
 ("SemArma","No weapon","Sem arma"),("Todos","All enemies","Todos os inimigos"),
 ("Imune","Immune","Imune"),("Resiste","Resists","Resiste"),("Normal","Normal","Normal"),("Fraco","Weak","Fraco"),
 ("Usos","uses","usos"),("Equipado","Equipped","Equipado"),("EmQuem","On whom?","Em quem?"),
 ("NaoServe","This one cannot receive it.","Este n~ao pode receber."),
 ("Repetir","Repeat last round","Repetir a /ultima rodada"),("Geral","Everyone attacks","Ataque geral"),
 ("Macros","Macros","Macros"),("Fugir","Run","Fugir"),
 ("DescRepetir","Same orders as the last round.","As mesmas ordens da rodada passada."),
 ("DescGeral","All attack the chosen target.","Todos atacam o alvo escolhido."),
 ("DescMacros","Saved sets of orders.","Ordens gravadas."),
 ("DescFugir","Try to escape.","Tenta escapar."),
 ("DeNovo","Try again","Tentar de novo"),("UltSave","Last save","/Ultimo save"),
 ("DescDeNovo","Restart this battle from the beginning.","Recome_ca esta batalha do in/icio."),
 ("DescUltSave","Go back to the last save.","Volta ao /ultimo save."),
 ("Poder","Power","Poder"),("Vazio","Nothing to use now.","Nada para usar agora."),("SemCombo","No combo possible now.","Nenhum combo poss/ivel agora."),("Barra","|","|"),("RepRodada","Repeat round","Repetir rodada"),
]
T += [("Alvo%d"%i,a,b) for i,(a,b) in enumerate([
 ("",""),("One enemy","Um inimigo"),("All enemies","Todos os inimigos"),("User","Quem usa"),
 ("One ally","Um aliado"),("All allies","Todo o grupo"),("One android","Um androide"),("All androids","Todos os androides"),
 ("Anyone","Qualquer um"),("Whole party","Todo o grupo")])]
T += [("Dano" if i==0 else "Dano%d"%i,a,b) for i,(a,b) in enumerate([
 ("Weapon damage","Dano de arma"),("Physical damage","Dano f/isico"),("Energy damage","Dano de energia"),("Fire damage","Dano de fogo"),
 ("Gravity damage","Dano de gravidade"),("Ice damage","Dano de gelo"),("Holy damage","Dano sagrado"),("Lightning damage","Dano de raio"),
 ("Light damage","Dano de luz"),("Disintegration","Desintegra_c~ao"),("Biological damage","Dano biol/ogico"),("Psychic damage","Dano ps/iquico"),
 ("Mechanical damage","Dano mec^anico"),("Light damage","Dano de luz"),("Destructive damage","Dano destrutivo"),("Damage","Dano")])]
EF = {0:("Special effect","Efeito especial"),2:("Instant death","Morte instant^anea"),3:("Lowers attack","Reduz o ataque"),
 4:("Lowers defense","Reduz a defesa"),6:("Lowers agility","Reduz a agilidade"),7:("Puts to sleep","Faz dormir"),
 8:("Seals techniques","Sela as t/ecnicas"),9:("Raises attack","Aumenta o ataque"),0xA:("Raises defense","Aumenta a defesa"),
 0xB:("Raises magic defense","Aumenta a defesa m/agica"),0xC:("Raises agility","Aumenta a agilidade"),
 0xD:("Raises resistances","Aumenta as resist^encias"),0xE:("Wakes up","Acorda"),0x12:("Restores HP","Recupera HP"),
 0x13:("Cures poison","Cura veneno"),0x14:("Cures paralysis","Cura paralisia"),0x15:("Revives","Revive"),
 0x16:("Full recovery","Recupera/c~ao total"),0x1B:("Poisons","Envenena"),0x1C:("Paralyzes","Paralisa"),
 0x1D:("Shuts down machines","Desliga m/aquinas"),0x21:("Lowers dexterity","Reduz a destreza"),
 0x26:("Raises dexterity","Aumenta a destreza"),0x27:("Restores stats","Restaura os atributos"),
 0x2B:("Raises stats by 20","Aumenta os atributos em 20")}
EF[0x16]=("Full recovery","Recupera tudo")
ini=len(T); chaves=sorted(EF)
T += [("Efeito%X"%k,*EF[k]) for k in chaves]
T += [("LB","LB","LB"),("RB","RB","RB")]
T += [("SP","SP","SP"),("DeDano","damage","de dano")]
TR={"/":1,"`":2,"^":3,"~":4,"_":5}
def cod(c):
    if "A"<=c<="Z": return ord(c)-64
    if "a"<=c<="z": return ord(c)-97+57
    if "0"<=c<="9": return ord(c)-48+27
    d={" ":0,"-":0x31,"!":0x32,"?":0x33,":":0x34,".":0x53,"'":0x54,",":0x55,"¿":letras.MENU["¿"],"¡":letras.MENU["¡"]}
    return d[c]
o=["; Gerado por tools/plus_batalha_texto.py. Não editar à mão.",""]
assert not set(espanhol_mod.BAT)-{t[0] for t in T}
for i,t in enumerate(T): o.append("PB_T_%s = %d"%(t[0],i))
o+=["","PB_Textos:"]+["\tdc.l\tPB_TxE%d, PB_TxP%d, PB_TxS%d"%(i,i,i) for i in range(len(T))]
for i,t in enumerate(T):
    for l,s in (("E",t[1]),("P",t[2]),("S",espanhol_mod.BAT.get(t[0],t[1]))):
        if s=="< >": b=[0x7F,6,0,0,0x7F,7,0,0]
        elif s=="|": b=[0x7F,8,0]
        else: b=[x for c in s for x in ((0x7F,TR[c]) if c in TR else (cod(c),))]
        o.append("PB_Tx%s%d:\tdc.b\t%s\t; %s"%(l,i,", ".join("$%02X"%x for x in b+[0xFF]),s))
o.append("\teven")
o.append("; número do texto por código de efeito ($00-$2B)")
o.append("PB_EfeitoTexto:")
o.append("\tdc.b\t"+", ".join(str(ini+chaves.index(k if k in EF else 0)) for k in range(0x2C)))
o.append("\teven")
Path(__file__).parent.parent.joinpath("ps4disasm/plus/batalha_texto.asm").write_text("\n".join(o)+"\n",encoding="utf-8",newline="\n")
print(len(T))
