extends RefCounted
const F=preload("forge.gd")
const C=preload("career.gd")
const MATS=["Scrap","Biomass","Genes"]
const BOSSES=["Iron Choir","Mother Rot","Ash Prince"]
const WARN=["At half hull, bombards every ally. Keep moving.","At half hull, poisons your wing and heals 70.","At half hull, escorts gain barriers and rush for 6s."]
const PARTS=[
	["Razor bore","Weapon","+4 pierce, −1 range",0,3],
	["Marrow feed","Weapon","Hits heal 12% of damage, −10% damage",1,3],
	["Royal sight","Weapon","+2.5 range, 12% slower reload",2,3],
	["Iron reliquary","Armor","+4 armor, −15% speed",0,4],
	["Molting veil","Armor","Regenerate 2 HP/s, −15 max HP",1,4],
	["Prince's mantle","Armor","+24% speed, −2 armor (min 0)",2,4],
	["Thunder heart","Legendary","Every fourth attack stuns for 1 second.",0,6],
	["Carrion seed","Legendary","Direct kills heal your whole wing for 14.",1,6],
	["Crown of ash","Legendary","Direct hits deal double below 30% target HP.",2,6]]
const TREES=[
	[["Ballistics","+1 pierce"],["Heat sink","10% shorter reload"],["Siege lens","+1.5 range"],["Bastion coils","+2 armor"]],
	[["Thick hide","+12 max HP"],["Fission","Regenerate 1 HP/s"],["Hunger","Direct kills restore 30 HP"],["Tendon graft","+20% speed"]],
	[["Pedigree","+10% speed"],["Vendetta","+12% weapon damage"],["Sovereign","Start with 5s of Surge"],["Royal guard","+24 max HP"]]]
const COST=[1,3,5,5]
const FIELDS=["waves","stock","history","gear","made","research","insight","branch","leader","trophies","scars","aliases","colors"]
var waves=[0,0,0]
var stock=[0,0,0]
var history={}
var gear={}
var made=0
var research=[0,0,0]
var insight=[0,0,0]
var branch=[-1,-1,-1]
var leader=[-1,-1,-1]
var trophies=[0,0,0]
var scars=[0,0,0]
var aliases={}
var colors={}
var hunt=-1
var burst=false
var loot=""

func read(cfg):
	for field in FIELDS:
		set(field,cfg.get_value("legacy",field,get(field)))

func write(cfg):
	for field in FIELDS:
		cfg.set_value("legacy",field,get(field))

func title(id):
	return aliases.get(id,C.NAMES[id])

func logbook(id):
	return history.get(id,{battles=0,wins=0,kills=0,survived=0,chiefs=0,close=0,damage=0,last="No deployments recorded"})

func owner(i):
	for id in gear:
		if i in gear[id]:
			return id
	return -1

func craft(id,i):
	var p=PARTS[i]
	var slot=floori(i/3.0)
	if not (made & (1<<i)):
		if stock[p[3]]<p[4] or (slot==2 and trophies[p[3]]==0):
			return false
		stock[p[3]]-=p[4]
		made|=1<<i
	var prev=owner(i)
	if prev>=0:
		gear[prev][slot]=-1
	if prev!=id:
		if not gear.has(id):
			gear[id]=[-1,-1,-1]
		gear[id][slot]=i
	return true

func study(h,i):
	var flag=1<<i
	if i>0 and not (research[h] & (1<<(mini(2,i)-1))):
		return
	if not (research[h] & flag):
		if insight[h]<COST[i]:
			return
		insight[h]-=COST[i]
		research[h]|=flag
	if i>=2:
		branch[h]=i

func outfit(u):
	var id=u.veteran
	var h=F.house(u.row)
	var book=logbook(id)
	u.parts=gear.get(id,[-1,-1,-1])
	u.commander=leader[h]==id
	u.regen=0
	if book.kills>=10:
		u.arm.hit*=1.06
	if book.chiefs>=1:
		u.arm.pierce+=1
	if book.close>=2:
		u.max_hp+=15
	for i in u.parts:
		match i:
			0:
				u.arm.pierce+=4
				u.arm.reach=maxf(1.5,u.arm.reach-1)
			1: u.arm.hit*=.9
			2:
				u.arm.reach+=2.5
				u.delay*=1.12
			3:
				u.block+=4
				u.speed*=.85
			4:
				u.max_hp-=15
				u.regen+=2
			5:
				u.speed*=1.24
				u.block=maxi(0,u.block-2)
	if research[h]&1:
		match h:
			0: u.arm.pierce+=1
			1: u.max_hp+=12
			2: u.speed*=1.1
	if research[h]&2:
		match h:
			0: u.delay*=.9
			1: u.regen+=1
			2: u.arm.hit*=1.12
	if branch[h]==2:
		match h:
			0: u.arm.reach+=1.5
			1: u.hunger=true
			2: u.boost=5
	if branch[h]==3:
		match h:
			0: u.block+=2
			1: u.speed*=1.2
			2: u.max_hp+=24
	u.hp=float(u.max_hp)

func prepare(a):
	burst=false
	a.regicide=true
	var lord=a.troops.filter(func(u):return u.team)[0]
	lord.warden=true
	lord.max_hp+=150+mini(trophies[hunt],6)*25
	lord.hp=float(lord.max_hp)
	lord.block+=scars[hunt]
	lord.arm.hit*=1.25


func phase(a):
	if burst or hunt<0:
		return
	var lord=a.troops.filter(func(u):return u.team)[0]
	if lord.hp>lord.max_hp*.5 or lord.hp<=0:
		return
	burst=true
	a.command.announce(WARN[hunt])
	if hunt==1:
		lord.hp=minf(lord.max_hp,lord.hp+70)
	for u in a.troops:
		if u.hp<=0:
			continue
		if hunt==0 and not u.team:
			a.hazards.append({pos=u.pos,time=3,team=1,radius=2.6})
		if hunt==1 and not u.team:
			u.venom=8
		if hunt==2 and u.team and u!=lord:
			u.boost=6
			u.guard=6

func settle(a,key):
	var win=a.winner==0
	var house=F.house(a.troops[0].row)
	var foes=a.troops.filter(func(u):return u.team)
	var enemy=F.house((foes[0] if foes.size() else a.industry.reserves[0]).row)
	var amount=(3 if win else 1)+mini(2,a.collected)
	if a.endless:
		waves[house]=maxi(waves[house],a.cleared)
		amount+=a.cleared
	var xp=2 if win else 1
	var extra=""
	if hunt>=0:
		if win:
			trophies[hunt]+=1
			scars[hunt]=0
			amount+=4
			extra="   •   "+PARTS[hunt+6][0]+" blueprint"
		else:
			scars[hunt]=mini(3,scars[hunt]+1)
			extra="   •   Rival armor +%d"%scars[hunt]
		hunt=-1
	stock[enemy]+=amount
	insight[house]+=xp
	loot="+%d %s   /   +%d insight"%[amount,MATS[enemy],xp]+extra
	for u in a.troops:
		if u.team or u.get("recruit",false):
			continue
		var b=logbook(u.veteran)
		b.battles+=1
		b.wins+=int(win)
		b.survived+=int(u.hp>0 and not u.losses)
		b.kills+=u.kills
		b.damage+=roundi(u.dealt)
		b.chiefs+=u.get("chiefs",0)
		b.close+=int(win and u.hp>0 and u.hp<=u.max_hp*.25)
		b.last="%s   /   %s   /   %d kills"%[key,"Won" if win else "Lost" if a.winner==1 else "Draw",u.kills]
		history[u.veteran]=b
