#!/usr/bin/env python3
"""Gera os textos e as tabelas da frente "campo" (ps4disasm/plus/campo_textos.asm): diário, mapa, combinações, curar.

    python tools/plus_campo.py

Letras da fonte das telas do Plus (tools/plus_opcoes.py). Diário: a ordem dos passos segue a tabela TalkOption_DialogueIDs do jogo.
"""
from pathlib import Path
from plus_opcoes import cod, COD
import espanhol_mod as ES
SAI = Path(__file__).resolve().parent.parent / "ps4disasm/plus"

# (marcas ligadas, marcas desligadas, onde EN, onde PT, o que fazer EN, o que fazer PT), do começo ao fim da história
PASSOS = [
    ([], [], "Piata", "Piata",
     "Alys is somewhere in the Motavia\nAcademy. Find her.", "Alys está em algum lugar da Academia\nde Motavia. Encontre-a."),
    (["AlysFound"], [], "Piata, Motavia Academy", "Piata, Academia de Motavia",
     "Talk to the principal in his office.\nHe is the one who hired you.", "Fale com o diretor na sala dele. Foi\nele quem contratou vocês."),
    (["PrincipalMeeting"], [], "Piata, Motavia Academy", "Piata, Academia de Motavia",
     "Go down to the basement of the Academy\nand deal with the monsters.", "Desça ao porão da Academia e acabe com\nos monstros."),
    (["HahnJoined"], [], "Piata, Academy basement", "Piata, porão da Academia",
     "Go down to the last floor of the\nbasement with Hahn and find where the\nmonsters come from.",
     "Desça com Hahn até o último andar do\nporão e descubra de onde vêm os\nmonstros."),
    (["Igglanova"], [], "Piata, Motavia Academy", "Piata, Academia de Motavia",
     "Go back to the principal and ask him\nabout the capsules in the basement.", "Volte ao diretor e pergunte sobre as\ncápsulas do porão."),
    (["PrincipalConfession"], [], "Zema", "Zema",
     "Professor Holt is in Birth Valley. The\nway in is in Zema, northeast of Piata,\npast Mile.",
     "O professor Holt está em Birth Valley.\nA entrada fica em Zema, a nordeste de\nPiata, depois de Mile."),
    (["HoltPetrified"], [], "Molcum", "Molcum",
     "Alshline cures petrification. Look for\nit in Molcum, a Motavian village south\nof Zema.",
     "A Alshline cura a petrificação. Procure\nem Molcum, vila de motavianos ao sul\nde Zema."),
    (["RuneJoined"], [], "Tonoe", "Tonoe",
     "There is still Alshline in Tonoe. Go to\nKrup, east of Molcum, and follow the\npath north.",
     "Ainda há Alshline em Tonoe. Vá até\nKrup, a leste de Molcum, e siga o\ncaminho para o norte."),
    (["TonoePathOpen"], [], "Tonoe", "Tonoe",
     "The rocks north of Krup are gone. Cross\nthe Valley Maze to reach Tonoe.",
     "As pedras ao norte de Krup sumiram.\nAtravesse o Labirinto do Vale para\nchegar a Tonoe."),
    (["GryzJoined"], [], "Tonoe, basement", "Tonoe, porão",
     "Go down to the storehouse under Tonoe\nwith Gryz and get the Alshline.",
     "Desça com Gryz ao depósito embaixo de\nTonoe e pegue a Alshline."),
    (["AlshlineFound"], [], "Zema", "Zema",
     "Take the Alshline to Zema and cure the\npeople who turned to stone.", "Leve a Alshline a Zema e cure as\npessoas petrificadas."),
    (["IgglanovaZema"], [], "Birth Valley", "Birth Valley",
     "Professor Holt went deeper into Birth\nValley. Go in by Zema and follow him\ninto the Bio-Plant.",
     "O professor Holt foi para o fundo de\nBirth Valley. Entre por Zema e siga até\na Bioplanta."),
    (["RikaJoined"], [], "Zio's Fort", "Forte de Zio",
     "Rescue the android Demi. Quicksand\nblocks the way from Mile: go around by\nNalya, Aiedo and Kadary.",
     "Resgate a androide Demi. A areia\nmovediça fecha o caminho de Mile: dê a\nvolta por Nalya, Aiedo e Kadary."),
    (["JuzaDefeated"], [], "Zio's Fort", "Forte de Zio",
     "Juza is beaten. Go up to the top of the\nfort and free Demi.", "Juza foi vencido. Suba até o alto do\nforte e solte Demi."),
    (["Zio"], [], "Machine Center", "Centro de Máquinas",
     "To cross the quicksand and find Rune,\nyou need the Land Rover. It is in the\nMachine Center, south of Krup.",
     "Para passar pela areia movediça e achar\nRune, você precisa do Land Rover. Ele\nestá no Centro de Máquinas, ao sul de\nKrup."),
    (["LandRover"], [], "Ladea Tower", "Torre Ladea",
     "Cross the quicksand to the east with\nthe Land Rover. Rune is in the Ladea\nTower, beyond Monsen and Termi.",
     "Atravesse a areia movediça do leste com\no Land Rover. Rune está na Torre Ladea,\ndepois de Monsen e Termi."),
    (["LandRover", "PlateSystem"], ["PlateEngine"], "Plate System", "Sistema de Placas",
     "The earthquakes come from the Plate\nSystem, northeast of Monsen. Go in and\nstop them.",
     "Os terremotos vêm do Sistema de Placas,\na nordeste de Monsen. Entre e faça-os\nparar."),
    (["RuneJoinedAgain"], [], "Ladea Tower", "Torre Ladea",
     "Climb to the top of the tower and get\nthe Psycho Wand, the only thing that\nbreaks Zio's barrier.",
     "Suba ao alto da torre e pegue a Psycho\nWand, a única coisa que quebra a\nbarreira de Zio."),
    (["AfterAlysDeath"], [], "Zio's Fort", "Forte de Zio",
     "Use the Psycho Wand to break the\nbarrier in Zio's Fort and go down to\nNurvus.",
     "Use a Psycho Wand para quebrar a\nbarreira no Forte de Zio e desça até\nNurvus."),
    (["ZioFortBarrier"], [], "Nurvus", "Nurvus",
     "The barrier is broken. Go down to the\nlast floor of Nurvus, under the fort,\nand stop the system.",
     "A barreira caiu. Desça ao último andar\nde Nurvus, embaixo do forte, e pare o\nsistema."),
    (["ZioNurvus"], [], "Zelan", "Zelan",
     "Go to the spaceport near Kadary and\nfly to Zelan, the artificial satellite.\nWren is there.",
     "Vá ao espaçoporto perto de Kadary e voe\naté Zelan, o satélite artificial. Wren\nestá lá."),
    (["WrenJoined"], [], "Zelan, cargo hold", "Zelan, compartimento de carga",
     "The trouble comes from Kuran, but Kuran\nis hidden. Take the Canceller from the\ncargo hold of Zelan.",
     "O problema vem de Kuran, mas Kuran está\ninvisível. Pegue o Anulador no\ncompartimento de carga de Zelan."),
    (["WrenJoined", "Canceller"], [], "Zelan", "Zelan",
     "You have the Canceller. Board the ship\nand set course for Kuran.", "O Anulador está com vocês. Embarque na\nnave e siga para Kuran."),
    (["ChaosSorcr"], [], "Ryuon", "Ryuon",
     "You need another ship to reach Kuran.\nAsk about it in the tavern in Ryuon,\nnorth of Raja's Temple.",
     "Para chegar a Kuran é preciso outra\nnave. Pergunte na taverna de Ryuon, ao\nnorte do Templo do Raja."),
    (["LandaleWhereabouts"], [], "Tyler", "Tyler",
     "The ship is under Tyler, northwest of\nRyuon. Look at the graves there.", "A nave está embaixo de Tyler, a\nnoroeste de Ryuon. Examine os túmulos."),
    (["TylerGrave"], [], "Tyler, Hangar", "Tyler, Hangar",
     "There was a passage under the grave.\nGo down and look for the ship.", "Havia uma passagem embaixo do túmulo.\nDesça e procure a nave."),
    (["DezoSpaceport"], [], "Kuran", "Kuran",
     "The Landale is yours. Fly from the\nspaceport south of Tyler to Kuran.", "A Landale é de vocês. Vá ao espaçoporto\nao sul de Tyler e voe até Kuran."),
    (["Kuran"], [], "Kuran", "Kuran",
     "Go through Kuran to the main block and\nfind out what is wrong.", "Atravesse Kuran até o bloco principal e\ndescubra o que há de errado."),
    (["DarkForce1"], [], "Reshel and Meese", "Reshel e Meese",
     "With the Ice Digger, go east through\nReshel to Meese. Talk to the espers\nupstairs in the inn of the sick.",
     "Com o Ice Digger, siga para o leste por\nReshel até Meese. Fale com os espers no\nandar de cima da pousada dos doentes."),
    (["RajaSick"], [], "Garuberk Tower", "Torre Garuberk",
     "Kyra went alone to the Garuberk Tower,\nin the northeast of Dezolis. Go after\nher.",
     "Kyra foi sozinha para a Torre Garuberk,\nno nordeste de Dezolis. Vá atrás dela."),
    (["CarnivorousTrees"], [], "Esper Mansion", "Mansão Esper",
     "Carnivorous trees guard the tower. Lutz\nmay know what to do: go to the Esper\nMansion, in the east.",
     "Árvores carnívoras cercam a torre. Lutz\ntalvez saiba o que fazer: vá à Mansão\nEsper, no leste."),
    (["InnerSanctuary"], [], "Esper Mansion", "Mansão Esper",
     "You may enter the inner sanctum. Go to\nthe end of it and meet Lutz.", "Vocês podem entrar no santuário. Vá até\no fim dele para ver Lutz."),
    (["LutzRevelation"], [], "Gumbious Temple", "Templo Gumbious",
     "The Eclipse Torch burns the carnivorous\ntrees. It is in the Gumbious Temple,\nwest of the Esper Mansion.",
     "A Tocha do Eclipse queima as árvores\ncarnívoras. Fica no Templo Gumbious, a\noeste da Mansão Esper."),
    (["EclipseTorchStolen"], [], "Spaceport, Dezolis", "Espaçoporto de Dezolis",
     "The torch was stolen and taken to the\nAir Castle. Board the Landale and\nsearch for the castle.",
     "A tocha foi roubada e levada para o\nCastelo Aéreo. Embarque na Landale e\nprocure o castelo."),
    (["AirCastleFound"], [], "Air Castle", "Castelo Aéreo",
     "Go through the Air Castle and take the\nEclipse Torch back.", "Atravesse o Castelo Aéreo e recupere a\nTocha do Eclipse."),
    (["XeAThoul"], [], "Air Castle", "Castelo Aéreo",
     "The thieves are beaten. Look for their\nmaster in the depths of the castle.", "Os ladrões foram vencidos. Procure o\nmestre deles no fundo do castelo."),
    (["Lashiec"], [], "Garuberk Tower", "Torre Garuberk",
     "Take the Eclipse Torch to the trees\naround the Garuberk Tower, in the\nnortheast of Dezolis.",
     "Leve a Tocha do Eclipse às árvores em\nvolta da Torre Garuberk, no nordeste de\nDezolis."),
    (["EclipseTorch"], [], "Garuberk Tower", "Torre Garuberk",
     "The way is open. Go up the tower and\nput an end to the snowstorm.", "O caminho está aberto. Suba a torre e\nacabe com a nevasca."),
    (["DarkForce2"], [], "Gumbious Temple", "Templo Gumbious",
     "A pillar of fire rose from the Gumbious\nTemple. Go there and look for the High\nPriest in its basement.",
     "Uma coluna de fogo subiu do Templo\nGumbious. Vá até lá e procure o Sumo\nSacerdote no subsolo."),
    (["Hydrofoil2"], [], "Soldiers' Temple", "Templo dos Guerreiros",
     "The Aero-Prism shows the way to Rykros.\nIt is on Motavia: from Krup, cross the\nsea to the islet with the Hydrofoil.",
     "O Aeroprisma mostra o caminho para\nRykros. Ele está em Motavia: saia de\nKrup e vá de Hydrofoil até a ilhota."),
    (["SethJoined"], [], "Island Cave", "Caverna da Ilha",
     "Cross the cave with Seth. The Soldiers'\nTemple is on the other side.", "Atravesse a caverna com Seth. O Templo\ndos Guerreiros fica do outro lado."),
    (["SoldiersTemple"], [], "Soldiers' Temple", "Templo dos Guerreiros",
     "You crossed the cave. Go into the\ntemple and find the Aero-Prism.", "Vocês atravessaram a caverna. Entre no\ntemplo e ache o Aeroprisma."),
    (["AeroPrism2"], [], "Soldiers' Temple", "Templo dos Guerreiros",
     "You have the Aero-Prism. Take it out of\nthe temple, to the sunlight.", "O Aeroprisma está com vocês. Leve-o\npara fora do templo, para a luz do sol."),
    (["DarkForce3Defeated"], [], "Rykros", "Rykros",
     "The course to Rykros is known. Go to a\nspaceport and board the Landale.", "O rumo de Rykros é conhecido. Vá a um\nespaçoporto e embarque na Landale."),
    (["Rykros"], [], "Silence Temple", "Templo do Silêncio",
     "Someone waits for you in the Silence\nTemple, in the center of Rykros.", "Alguém espera vocês no Templo do\nSilêncio, no centro de Rykros."),
    (["LeRoof"], [], "Rykros", "Rykros",
     "Climb the Courage Tower, southeast, and\nthe Strength Tower, northwest. Beat the\nkeeper of each one and take all the\nrings.",
     "Suba a Torre da Coragem, a sudeste, e a\nTorre da Força, a noroeste. Vença o\nguardião de cada uma e pegue todos os\nanéis."),
    (["LeRoof", "CourageTowerChests"], [], "Strength Tower", "Torre da Força",
     "One tower left: beat the keeper of the\nStrength Tower, in the northwest, and\ntake all its rings.",
     "Falta uma torre: vença o guardião da\nTorre da Força, a noroeste, e pegue\ntodos os anéis."),
    (["LeRoof", "StrengthTowerChests"], [], "Courage Tower", "Torre da Coragem",
     "One tower left: beat the keeper of the\nCourage Tower, in the southeast, and\ntake all its rings.",
     "Falta uma torre: vença o guardião da\nTorre da Coragem, a sudeste, e pegue\ntodos os anéis."),
    (["CourageTowerChests", "StrengthTowerChests"], [], "Silence Temple", "Templo do Silêncio",
     "You have the rings of both towers. Go\nback to Le Roof in the Silence Temple.", "Os anéis das duas torres estão com\nvocês. Volte a Le Roof no Templo do\nSilêncio."),
    (["LeRoofStory2"], [], "Esper Mansion, Dezolis", "Mansão Esper, Dezolis",
     "Rune wants to show you something. Go\ndown past the inner sanctum of the\nEsper Mansion.",
     "Rune quer mostrar uma coisa. Desça além\ndo santuário da Mansão Esper."),
    (["ElsydeonCave"], [], "Sacred Sword Cave", "Caverna da Espada",
     "Reach the end of the cave below the\nEsper Mansion.", "Chegue ao fim da caverna embaixo da\nMansão Esper."),
    (["Elsydeon"], [], "Spaceport, Dezolis", "Espaçoporto de Dezolis",
     "Something is happening on Motavia. Go\nback to the Landale, at the spaceport\nsouth of Tyler.",
     "Algo acontece em Motavia. Volte à\nLandale, no espaçoporto, ao sul de\nTyler."),
    (["Reunion"], [], "The Edge, Motavia", "A Beirada, Motavia",
     "The last battle. Go into the great\nchasm north of Piata and reach its\nheart.", "A última batalha. Entre no grande\nabismo ao norte de Piata e chegue ao\ncoração dele."),
    (["AngerTower"], ["AngerTowerEnd"], "The Edge, Motavia", "A Beirada, Motavia",
     "The last battle is in the great chasm\nnorth of Piata. Before it, if you want,\nface the trial at the top of the Anger\nTower, on Rykros.",
     "A última batalha é no grande abismo ao\nnorte de Piata. Antes, se quiser, passe\npela prova no alto da Torre da Ira, em\nRykros."),
]
# trabalhos da Guilda, uma linha por etapa: (ligada, desligada, desligada, EN, PT). Só um trabalho por vez é aceito; o do fazendeiro é
# cancelado pela própria Guilda depois da Elsydeon se o verme não foi vencido.
PAGA = ("The job is done. Go to the Hunters'\nGuild in Aiedo to report it.", "O trabalho foi feito. Vá à Guilda dos\nCaçadores, em Aiedo, prestar contas.")
GUILDA = [
    ("TheRanchOwner", "MileRanchOwner", "Elsydeon", "Mile: talk to the ranch owner.", "Mile: fale com o dono da fazenda."),
    ("MileRanchOwner", "MileSandWorm", "Elsydeon", "Mile: walk around the ranch until the\nsand worm shows up.", "Mile: ande pela fazenda até o verme de\nareia aparecer."),
    ("MileSandWorm", "RanchOwnerFee", None, *PAGA),
    ("TinkerbellsDog", "RockyOwner", None, "Aiedo: go to the house of the\nTinkerbells, in the east of town.", "Aiedo: vá à casa dos Tinkerbell, no\nleste da cidade."),
    ("RockyOwner", "RockyHome", None, "Look for Rocky in the other towns. He\ncannot resist a sweet.", "Procure Rocky nas outras cidades. Ele\nnão resiste a um doce."),
    ("RockyHome", "RockyFee", None, *PAGA),
    ("MissingStudent", "DormOwner", None, "Piata: talk to the manager of the\nstudent dormitory.", "Piata: fale com o responsável pelo\nalojamento de estudantes."),
    ("DormOwner", "StudentSick", None, "The student is not in Piata. Look for\nher in the church in Kadary.", "A estudante não está em Piata. Procure\nna igreja de Kadary."),
    ("StudentSick", "StudentRecovered", None, "Kadary, inn: the student is weak. Bring\nher something nourishing.", "Kadary, pousada: a estudante está\nfraca. Traga algo bem nutritivo."),
    ("StudentRecovered", "StudentFee", None, *PAGA),
    ("FissureOfFear", "TallasMother", None, "Monsen: go to Eddie's house, next to\nthe crack in the ground.", "Monsen: vá à casa de Eddie, ao lado da\nfenda no chão."),
    ("TallasMother", "FractOoze", None, "Monsen: go down the crack and look for\nEddie's son.", "Monsen: desça pela fenda e procure o\nfilho de Eddie."),
    ("FractOoze", "FissureOfFearFee", None, *PAGA),
    ("StainInLife", "MissingGirlsMom", None, "Uzo: go to the house of the village\nchief.", "Uzo: vá à casa do chefe da vila."),
    ("MissingGirlsMom", "BailPaid", None, "The two sisters went shopping in Aiedo.\nFind them and get them out of trouble.", "As duas irmãs foram às compras em\nAiedo. Ache as duas e tire-as da\nenrascada."),
    ("BailPaid", "GirlsBailedOut", None, "Aiedo, jail: talk to the two sisters.", "Aiedo, cadeia: fale com as duas irmãs."),
    ("GirlsBailedOut", "StainInLifeFee", None, *PAGA),
    ("DyingBoy", "Culvers", None, "Torinco: go to the Culvers house, at\nthe back of the village.", "Torinco: vá à casa dos Culvers, no\nfundo da vila."),
    ("Culvers", "AlisSword", None, "Buy something in the gift shop in Termi\nand give it to the boy in Torinco.", "Compre algo na loja de lembranças de\nTermi e dê ao menino, em Torinco."),
    ("AlisSword", "CulversAfterRecovery", None, "Torinco: tell Mr. Culvers that his son\nis well.", "Torinco: conte ao senhor Culvers que o\nfilho dele está bem."),
    ("CulversAfterRecovery", "DyingBoyFee", None, *PAGA),
    ("ManWithTwist", "Sekreas", None, "Torinco: talk to Sekreas, in the middle\nhouse.", "Torinco: fale com Sekreas, na casa do\nmeio."),
    ("Sekreas", "KingRappy", None, "Find the boss of the birds in the cave\nnortheast of Torinco.", "Ache o chefe dos pássaros na caverna a\nnordeste de Torinco."),
    ("KingRappy", "ManWithTwistFee", None, *PAGA),
    ("SilverSoldier", "ZemaOldMan", None, "Zema: talk to the elder, in the house\nat the back of the village.", "Zema: fale com o ancião, na casa do\nfundo da vila."),
    ("ZemaOldMan", "Dominators", None, "The machines come from the northeast of\nZema. Search Vahal Fort.", "As máquinas vêm do nordeste de Zema.\nReviste o Forte Vahal."),
    ("Dominators", "SilverSoldierFee", None, *PAGA),
]
T = {
    "Diario": ("JOURNAL", "DIÁRIO"), "Mapa": ("MAP", "MAPA"), "Curar": ("HEAL THE PARTY", "CURAR O GRUPO"), "Combos": ("COMBOS", "COMBINAÇÕES"),
    "It_Diario": ("Journal", "Diário"), "It_Mapa": ("World map", "Mapa do mundo"), "It_Curar": ("Heal: techniques", "Curar: técnicas"), "It_CurarIt": ("Heal: items", "Curar: itens"),
    "CurarIt": ("HEAL WITH ITEMS", "CURAR COM ITENS"),
    "It_Combos": ("Combos", "Combinações"),
    "Objetivo": ("WHERE TO GO", "PARA ONDE IR"), "Guilda": ("GUILD JOB", "TRABALHO DA GUILDA"), "Aj_Volta": ("B: back", "B: volta"),
    "Mp_Aj": ("Up/Down: places   B: back", "Cima/Baixo: lugares   B: volta"),
    "Mp_Aj2": ("<>: world   Up/Down: places   B: back", "<>: mundo  Cima/Baixo: lugares  B"),
    "Mp_Aqui": ("You are here", "Você está aqui"), "Mp_Sem": ("Nothing explored yet", "Nada explorado ainda"),
    "Cb_Pode": ("+ ready with this party", "+ pronta com este grupo"), "Cb_Ordem": ("In this order:", "Nesta ordem:"),
    "Cb_Livre": ("In any order:", "Em qualquer ordem:"), "Cb_Ou": ("or", "ou"), "Cb_Ninguem": ("nobody here", "ninguém aqui"),
    "Cu_Gasta": ("TP to spend:", "TP a gastar:"), "Cu_GastaIt": ("Items to use:", "Itens a usar:"), "Cu_Sim": ("C: heal   B: back", "C: cura   B: volta"), "Cu_SimX": ("A: heal   B: back", "A: cura   B: volta"),
    "Cu_Nada": ("Nobody needs healing.", "Ninguém precisa de cura."), "Cu_Sem": ("No technique or TP to heal.", "Sem técnica ou TP para curar."), "Cu_SemIt": ("No items to heal with.", "Sem itens para curar."),
    "Cu_Parcial": ("Someone will still need healing.", "Ainda vai faltar curar alguém."), "Cu_Feito": ("TP spent:", "TP gasto:"), "Cu_FeitoIt": ("Items used:", "Itens usados:"),
    "Cu_I0": ("Monomate", "Monomate"), "Cu_I1": ("Dimate", "Dimate"), "Cu_I2": ("Trimate", "Trimate"), "Cu_I3": ("Antidote", "Antídoto"),
    "Cu_I4": ("Cure-paral", "Antiparalisia"), "Cu_I5": ("Moon Dew", "Orvalho da Lua"), "Cu_I6": ("Repair Kit", "Kit de Reparo"),
    "Cu_Cab": ("HP          TP", "HP          TP"), "Cu_Andr": ("Androids are not healed by techniques.", "Técnicas não curam androides."),
}
NOMES_CB = [("Paladin Blow", "Golpe Paladino"), ("Fire Storm", "Chuva de Fogo"), ("Blizzard", "Nevasca"), ("Conduct Thunder", "Trovão Condutor"),
            ("Grand Cross", "Grande Cruz"), ("Silent Wave", "Onda Silenciosa"), ("Shooting Star", "Estrela Cadente"), ("Triblaster", "Tri-Rajada"),
            ("Holocaust", "Holocausto"), ("Black Hole", "Buraco Negro"), ("Circuit Breaker", "Quebra-Circuito"), ("Purify Light", "Luz Purificadora"),
            ("Lethal Image", "Imagem Letal"), ("Destruct", "Destruição")]
FOGO, VENTO, GELO = ["Tech Foi", "Tech Gifoi", "Tech Nafoi", "Skill Flaeli", "Skill Flaeli2"], \
    ["Tech Zan", "Tech Gizan", "Tech Nazan", "Skill Hewn", "Skill Hewn2"], ["Tech Wat", "Tech Giwat", "Tech Nawat"]
TAND, GRA = ["Skill Tandle", "Skill Tandle2"], ["Tech Gra", "Tech Gigra", "Tech Nagra"]
# o que cada participante usa; ordenada?
COMBOS = [(0, [["Skill Rayblade"], ["Skill Astral"]]), (0, [FOGO, VENTO]), (0, [GELO, VENTO]), (1, [GELO, TAND]),
          (0, [["Skill Crosscut"], ["Skill Efess"]]), (0, [["Skill Airslash"], ["Skill Phonon"]]), (1, [["Skill Burstroc"], FOGO]),
          (0, [["Tech Foi"], ["Tech Wat"], ["Tech Tsu"]]), (0, [["Tech Savol"], ["Skill Diem"]]), (0, [GRA, ["Skill Negatis"]]),
          (0, [TAND, ["Skill Hijammer"]]), (0, [["Skill Efess"], ["Skill Holyword"]]), (0, [["Skill Illusion"], ["Skill Death"]]),
          (1, [["Tech Deban"], ["Tech Megid"], ["Skill Legeon"], ["Skill Posibolt"]])]
GRUPOS = {"Tech Foi,5": ("Foi, Gifoi, Nafoi, Flaeli",) * 2, "Tech Zan,5": ("Zan, Gizan, Nazan, Hewn",) * 2, "Tech Wat,3": ("Wat, Giwat, Nawat",) * 2,
          "Skill Tandle,2": ("Tandle",) * 2, "Tech Gra,3": ("Gra, Gigra, Nagra",) * 2, "Skill Rayblade,1": ("Rayblade", "Lâmina de Luz"),
          "Skill Astral,1": ("Astral",) * 2, "Skill Crosscut,1": ("Crosscut", "Corte Cruzado"), "Skill Efess,1": ("Efess",) * 2,
          "Skill Airslash,1": ("Air Slash", "Corte Aéreo"), "Skill Phonon,1": ("Phonon", "Maser Fônon"), "Skill Burstroc,1": ("Burst Roc",) * 2,
          "Tech Foi,1": ("Foi",) * 2, "Tech Wat,1": ("Wat",) * 2, "Tech Tsu,1": ("Tsu",) * 2, "Tech Savol,1": ("Savol",) * 2,
          "Skill Diem,1": ("Diem",) * 2, "Skill Negatis,1": ("Negatis",) * 2, "Skill Hijammer,1": ("Hyper Jammer", "Hyper-Jammer"),
          "Skill Holyword,1": ("Holy Word", "Verbo Sagrado"), "Skill Illusion,1": ("Illusion", "Ilusão"), "Skill Death,1": ("Death", "Morte"),
          "Tech Deban,1": ("Deban",) * 2, "Tech Megid,1": ("Megid",) * 2, "Skill Legeon,1": ("Legeon",) * 2, "Skill Posibolt,1": ("Positron Bolt",) * 2}
# lugares no mapa: mundo, x, y em pontos do mapa de 256x256, índice em PlaceNames (coordenadas das passagens do jogo)
LUG = [(0, 46, 141, 0), (0, 61, 100, 1), (0, 99, 82, 2), (0, 109, 152, 6), (0, 83, 158, 5), (0, 151, 88, 8), (0, 81, 42, 10), (0, 36, 59, 12),
       (0, 49, 82, 14), (0, 181, 102, 18), (0, 225, 118, 20), (0, 15, 182, 42), (0, 193, 178, 43), (0, 57, 94, 15), (0, 208, 140, 21),
       (0, 33, 72, 13), (0, 37, 52, 13), (0, 119, 154, 40), (0, 129, 120, 7), (0, 149, 92, 7), (0, 75, 36, 11), (0, 115, 180, 17), (0, 53, 90, 50),
       (0, 197, 82, 19), (0, 163, 40, 44), (0, 219, 168, 53), (0, 56, 112, 49),
       (1, 127, 44, 31), (1, 37, 82, 25), (1, 65, 32, 28), (1, 147, 52, 32), (1, 15, 68, 26), (1, 122, 75, 35), (1, 35, 2, 29), (1, 85, 96, 36),
       (1, 127, 14, 30), (1, 13, 72, 50), (1, 232, 55, 34), (1, 126, 69, 37), (1, 37, 94, 24), (1, 187, 6, 39),
       (2, 129, 128, 45), (2, 65, 64, 47), (2, 193, 192, 46), (2, 69, 192, 51)]

L = ["; Gerado por tools/plus_campo.py: não editar à mão.", *[f"CpG_{n} = {COD[c]}" for n, c in (("Mais", "+"), ("Menos", "-"), ("Barra", "/"))], "; Fonte das telas do Plus; $FE quebra a linha, $FF termina. Cada par: inglês, português.", "\teven"]
corpo = []


def par(nome, en, pt, es, maxl=39, maxn=4, salta=False):
    for s in (en, pt, es):
        assert len(s.split("\n")) <= maxn, (nome, s)
        for l in s.split("\n"):
            assert len(l) <= maxl, (nome, l, len(l))
    L.append(f"CpT_{nome}:\tdc.l\tCpTe_{nome}, CpT{'e' if en == pt else 'p'}_{nome}, CpT{'e' if es == en else 'p' if es == pt else 's'}_{nome}")
    for p, s in (("e", en),) + (() if en == pt else (("p", pt),)) + (() if es in (en, pt) else (("s", es),)):
        b = cod(s.replace("\n", "\n\n") if salta else s)
        corpo.append(f"CpT{p}_{nome}:")
        for i in range(0, len(b), 24):
            corpo.append("\tdc.b\t" + ", ".join(f"${x:02X}" for x in b[i:i + 24]))


assert len(ES.PASSOS) == len(PASSOS) and len(ES.GUILDA) == len(GUILDA) and len(ES.COMBOS) == len(NOMES_CB) and not set(ES.CAMPO) - set(T)
for k, (en, pt) in T.items():
    par(k, en, pt, ES.CAMPO.get(k, en))
for i, (en, pt) in enumerate(NOMES_CB):
    par(f"Cb{i}", en, pt, ES.COMBOS[i], 16)
ch = {k: f"Gr{i}" for i, k in enumerate(GRUPOS)}
for k, (en, pt) in GRUPOS.items():
    par(ch[k], en, pt, ES.GRUPOS.get(en, en), 26)
for i, p in enumerate(PASSOS):
    par(f"On{i}", p[2], p[3], ES.PASSOS[i][0])
    par(f"Pa{i}", p[4], p[5], ES.PASSOS[i][1], 39, 4, True)
for i, g in enumerate(GUILDA):
    par(f"Gu{i}", g[3], g[4], ES.GUILDA[i])
nf = lambda n: f"EventFlag_{n}"
L += ["", "; diário: do passo mais novo ao mais velho; vale o primeiro que serve. ligada, ligada, desligada, 0 ($FF = tanto faz), onde, texto",
      f"CpD_Passos_N = {len(PASSOS)}", "CpD_Passos:"]
for i in range(len(PASSOS) - 1, -1, -1):
    s, n = PASSOS[i][:2]
    s = [nf(x) for x in s] + ["$FF"] * (2 - len(s)); n = [nf(x) for x in n] + ["$FF"] * (1 - len(n))
    L += [f"\tdc.b\t{s[0]}, {s[1]}, {n[0]}, {i}", f"\tdc.l\tCpT_On{i}, CpT_Pa{i}"]
L += ["CpD_Guilda:"] + [f"\tdc.b\t{nf(a)}, {nf(b)}, {nf(c) if c else '$FF'}, 0\n\tdc.l\tCpT_Gu{i}" for i, (a, b, c, *_) in enumerate(GUILDA)] + ["\tdc.w\t$FFFF"]
L += ["", "; combinações: nome, ordenada.b, participantes.b, e para cada um: texto.l, quantas.b, técnicas (habilidade = $80+n), tudo em 12 bytes", "CpD_Combos:"]
L += [f"\tdc.l\tCpD_Cb{i}" for i in range(14)]
for i, (o, ps) in enumerate(COMBOS):
    L += [f"CpD_Cb{i}:", f"\tdc.l\tCpT_Cb{i}", f"\tdc.b\t{o}, {len(ps)}"]
    for p in ps:
        ids = [("$80|SkillID_" if x[0] == "S" else "TechID_") + x.split()[1] for x in p]
        L += [f"\tdc.l\tCpT_{ch[p[0] + ',' + str(len(p))]}", "\tdc.b\t" + ", ".join([str(len(ids))] + ids + ["0"] * (7 - len(ids)))]
L += ["", "; lugares do mapa: mundo, x, y, nome", f"CpD_Lugares_N = {len(LUG)}", "CpD_Lugares:"] + [f"\tdc.b\t{a}, {b}, {c}, {d}" for a, b, c, d in LUG]
L += [""] + corpo + ["\teven"]
(SAI / "campo_textos.asm").write_text("\n".join(L) + "\n", encoding="utf-8", newline="\n")
print(len(PASSOS), "passos,", len(LUG), "lugares")
