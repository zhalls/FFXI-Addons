-- Reference metadata: retail community documentation, not server-specific AI proof.
-- https://ffxi.gamerescape.com/wiki/Trust_Magic (jobs)
-- Individual Trust pages at https://ffxi.gamerescape.com/wiki/Trust:NAME
-- Valaineral/Volker: https://www.ffxiah.com/forum/topic/47227/you-and-what-army-trust-ciphers-guide/
-- Tenzen variants, Zeid II and Valaineral jobs also corroborated by local diagnostics.
-- Missing fields intentionally unknown; never infer abilities from job alone.
local m={}
local function add(name,jobs,role,abilities) m[name]={jobs=jobs,role=role or 'Unknown',abilities=abilities or {}} end
add('Adelheid','SCH','Offensive caster',{'Cure','Helix','Storm','Paralyzing Microtube'})
add('Ayame','SAM','Melee DPS',{'Hasso','Third Eye','Meditate'})
add('Cherukiki','WHM','Healer',{'Cure','Haste','Regen','Silence'})
add('Curilla','PLD','Tank',{'Sentinel','Flash','Cure'})
add('Excenmille','PLD','Melee DPS',{'Sentinel','Flash','Cure'})
add('Halver','PLD/WAR','Melee DPS',{'Provoke','Sentinel','Rampart','Penta Thrust'})
add('Joachim','BRD/WHM','Support',{'March','Ballad','Madrigal','Elegy','Cure'})
add('Koru-Moru','RDM','Support',{'Haste','Refresh','Dispel','Cure','Convert','Phalanx'})
add('Kupipi','WHM','Healer',{'Cure','Erase','Protectra','Shellra'})
add('Lion II','THF/NIN','Melee DPS',{'Utsusemi','Pirate Pummel','Powder Keg','Grapeshot','Walk the Plank'})
add('Mihli Aliapoh','WHM','Healer',{'Cure','Protectra','Shellra','Afflatus Solace','Hexa Strike'})
add('Naji','WAR','Melee DPS',{'Provoke','Vorpal Blade'})
add('Nashmeira II','PUP/WHM','Healer',{'Cure','Curaga','Erase','Imperial Authority'})
add('Prishe II','MNK/WHM','Melee DPS',{'Curaga','Knuckle Sandwich','Auroral Uppercut','Nullifying Dropkick'})
add('Semih Lafihna','RNG','Ranged DPS',{'Barrage','Sharpshot','Stealth Shot','Lux Arrow','Stellar Arrow'})
add('Tenzen','SAM','Melee DPS',{'Amatsu: Kazakiri','Amatsu: Tsukikage','Amatsu: Torimai'})
add('Tenzen II','SAM/RNG','Ranged DPS',{'Oisoya'})
add('Valaineral','PLD/WAR','Tank',{'Provoke','Flash','Cure','Sentinel','Uriel Blade'})
add('Zeid II','DRK/WAR','Melee DPS',{'Stun','Last Resort','Souleater','Ground Strike'})
add('Shantotto II','BLM','Offensive caster',{'Elemental magic'})
add('Volker','WAR','Melee DPS',{'Provoke','Berserk-Ruf'})
-- Additional documented jobs; role and ability records pending individual review.
local groups={WAR={'Iron Eater','Abquhbah','Cid'},PLD={'Rahal'},['PLD/WAR']={'Trion','August','Mnejing'},THF={'Nanaa Mihgo','Lion','Aldo','Aldo (UC)'},['BLM/RDM']={'Ajido-Marujido'},BLM={'Shantotto','Gadalar','D. Shantotto','Robel-Akbel','Kukki-Chebukki','Kayeel-Payeel'},RDM={'Rainemard','Arciela','Arciela II'},MNK={'Prishe','Zazarg','Maat','Abenzio','Lhe Lhangavo'},BRD={'Ulmia'},['PUP/WHM']={'Nashmeira'},['NIN/WAR']={'Gessho'},WHM={'Ingrid','Ygnas','Pieuje (UC)','Yoran-Oran (UC)'},DNC={'Lilisette','Mayakov'},['DRG/WHM']={'Shikaree Z'},['SAM/DRG']={'AAGK'},['PLD/WHM']={'AAEV'},['BST/THF']={'AAMR'},['BLM/DRK']={'AATT'},['WHM/RDM']={'Apururu (UC)'},SAM={'Ayame (UC)','Iroha','Gilgamesh'},['DRG/WAR']={'Flaviria (UC)'},['WAR/MNK']={'I. Shield (UC)'},['THF/WAR']={'Jakoh (UC)','Naja (UC)'},['MNK/WAR']={'Maat (UC)','Naja Salaheem'},['GEO/WHM']={'Sylvie (UC)'},DRK={'Zeid','Balamor'},['THF/BLM']={'Lehko Habhoka'},['COR/NIN']={'Luzaf'},RNG={'Najelith','Margret'},GEO={'Star Sibyl','Kuyin Hathdenna','Brygid','Sakura','Moogle'},['DNC/WAR']={'Uka Totlihn','Mumor'},['WHM/SMN']={'Karaha-Baruha'},['RDM/WHM']={'Ovjang','King of Hearts'},['RNG/WAR']={'Elivira'},['SAM/PLD']={'Noillurie'},['BST/WAR']={'Lhu Mhakaracca'},['WHM/WAR']={'Ferreous Coffin'},['RUN/WAR']={'Amchuchu'},COR={'Qultada'}}
for jobs,names in pairs(groups) do for _,name in ipairs(names) do if not m[name] then add(name,jobs) end end end
return m
