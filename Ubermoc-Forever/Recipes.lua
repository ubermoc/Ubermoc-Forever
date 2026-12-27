-- Made by tools/build_recipes.py from Profit (MIT, Copyright (c) 2026 seth; game build 1.60.1.71346) and ForeverProfessional (GPL-3.0). Do not edit; see THIRD-PARTY.md.
-- Kept as text and taken apart by Crafting.lua when it is asked for, so it costs next to nothing until then.
-- R[skill line]: spell|name|item made|how many|skill to learn|yellow from|grey from|a: comes with the profession, t: trainer, v: recipe from a vendor, o: other|price of learning|recipe item|sellers name@map@side|materials|tools and place
-- I: item|name|a vendor pays|a vendor asks (only for what vendors always have)
local _, UF = ...
local R = {}
UF.RECIPES = R
R[129] = [==[
30021|Crystal Infused Bandage|23684|4||300|360|o|0|0||23567:1,14047:10|
3275|Linen Bandage|1251|1|1|30|60|a|0|0||2589:1|
1244431|Minor Healing Potion|118|1|1|55|95|t|100|0||3371:1,2678:1,2447:1|
1230117|First Aid Kit|279968|1|20|20|20|t|100|0||1251:3,159:1|
3276|Heavy Linen Bandage|2581|1|40|50|100|t|100|0||2589:2|
1244432|Lesser Healing Potion|858|1|55|85|125|t|150|0||3371:1,2678:2,2450:1|
7934|Anti-Venom|6452|3|80|80|150|t|250|0||1475:1|
3277|Wool Bandage|3530|1|80|80|150|t|250|0||2592:1|
1259342|Simple Poultice|255716|3|90|90|160|t|250|0||3174:1,2678:1,2723:1|
1244433|Healing Potion|929|1|110|135|175|t|800|0||3372:1,2692:1,2453:1|
3278|Heavy Wool Bandage|3531|1|115|115|185|t|1000|0||2592:2|
1259347|Woolen Tourniquet|255720|1|120|120|190|t|1200|0||2592:2,2321:2|
7935|Strong Anti-Venom|6453|3|130|130|200|o|0|6454||1288:1|
1259343|Clever Poultice|255717|3|140|160|220|o|0|255724||1468:1,3713:1,2686:1|
1262996|Toxin Study|279940|1|140|140|140|o|0|273105||6452:1,8544:2,4470:2|
7928|Silk Bandage|6450|1|150|150|210|t|5000|0||4306:1|
1244434|Greater Healing Potion|1710|1|155|175|215|o|0|255723||3372:1,2692:3,3357:1|
7929|Heavy Silk Bandage|6451|1|180|180|240|v|2200|16112|Deneb Walker@1417@A;Balai Lok'Wein@1413@H|4306:2|
1259348|Leather Tourniquet|255721|1|200|220|280|o|0|255726||4304:2,4291:2|
10840|Mageweave Bandage|8544|1|210|210|270|v|5000|16113|Deneb Walker@1417@A;Balai Lok'Wein@1413@H|4338:1|
1259344|Superior Poultice|255718|3|210|225|285|o|0|255727||7070:1,2692:1,2596:1|
1259341|Potent Anti-Venom|255715|3|215|230|290|o|0|255728||255645:1|
1244435|Superior Healing Potion|3928|1|215|230|270|o|0|255725||8925:1,3713:1,8838:1|
10841|Heavy Mageweave Bandage|8545|1|240|240|300|t|0|0||4338:2|
18629|Runecloth Bandage|14529|1|260|260|320|t|0|0||14047:1|
1259349|Surgical Tourniquet|255722|1|265|280|340|o|0|255730||8170:2,14047:2,8343:2|
1244436|Major Healing Potion|13446|1|275|290|330|v|80000|255729|Pexmit@2482@A;Pexmit@2482@H|8925:1,3713:3,13464:1|
1259345|Powerful Poultice|255719|3|280|295|355|o|0|255731||7080:1,2692:1,2594:1|
18630|Heavy Runecloth Bandage|14530|1|290|290|350|t|0|0||14047:2|
470349|Dense Runecloth Bandage|232433|1|300|315|340|o|0|232434||14530:2|
1263001|Plague Doctor's Laboratory|279951|1|300|300|300|o|0|273118||4470:2,6453:2,14530:5|
23787|Powerful Anti-Venom|19440|3|300|300|360|v|100000|19442|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|19441:1|
]==]
R[164] = [==[
1214257|Black Grasp of the Destroyer|234086|1||320|340|o|0|0||22203:8,22202:24,12810:8,13512:1|Blacksmith Hammer, Anvil
430397|Blackfathom Sharpening Stone|211845|1||100|120|o|0|0||2863:1,10938:1|
16965|Bleakwood Hew|12769|1||270|295|o|0|0||12359:30,12803:6,8153:6,12799:6,12644:2,8170:8|Blacksmith Hammer, Anvil
16986|Blood Talon|12795|1||325|350|o|0|0||12655:10,12360:10,12662:8,7910:10,12644:2|Blacksmith Hammer, Master Forge
16987|Darkspear|12802|1||325|350|o|0|0||12655:20,12804:20,12364:2,12800:2,12644:2|Blacksmith Hammer, Master Forge
461716|Deadly Heartseeker|227884|1||320|340|o|0|0||12360:10,12655:10,12810:2,7910:6,12800:6,12799:6,12644:4|Blacksmith Hammer, Anvil
461714|Desecration|227857|1||315|340|o|0|0||12359:40,12360:2,12662:16,12808:8,12361:2,12644:2,8170:4|Blacksmith Hammer, Anvil
1214309|Dreamscale Visor|234487|1||320|340|o|0|0||12360:20,12810:4,8146:8,20381:8,12803:4|Blacksmith Hammer, Anvil
1213746|Heavy Obsidian Belt|234319|1||320|340|o|0|0||22202:14,12655:4,7076:2,19726:4|Blacksmith Hammer, Anvil
16967|Inlaid Thorium Hammer|12772|1||270|295|o|0|0||12359:30,3577:4,6037:2,12361:2,8170:4|Blacksmith Hammer, Anvil
8366|Ironforge Chain|6730|1||80|120|o|0|0||2840:12,774:2,3470:2|Blacksmith Hammer, Anvil
8368|Ironforge Gauntlets|6733|1||140|170|o|0|0||2841:8,1210:3,3478:4|Blacksmith Hammer, Anvil
1213709|Ironvine Belt|234288|1||320|340|o|0|0||12655:8,12803:4,19726:4|Blacksmith Hammer, Anvil
1213715|Ironvine Breastplate|234292|1||320|340|o|0|0||12655:14,19726:8,12360:8,12803:4|Blacksmith Hammer, Anvil
1213711|Ironvine Gloves|234290|1||320|340|o|0|0||12655:12,19726:4,12803:2|Blacksmith Hammer, Anvil
1214270|Jagged Obsidian Shield|234459|1||320|340|o|0|0||22203:8,22202:24,12655:8,7076:4|Blacksmith Hammer, Anvil
1213748|Light Obsidian Belt|234321|1||320|340|o|0|0||22202:14,12810:6,19726:4|Blacksmith Hammer, Anvil
9942|Mithril Plate Gloves|7925|1||215|235|o|0|0||3860:8,4234:6,4338:4|Blacksmith Hammer, Anvil
1213643|Obsidian Grinding Stone|234004|1||315|330|o|0|0||22202:5|Blacksmith Hammer, Anvil
1214274|Obsidian Mail Tunic|234460|1||320|340|o|0|0||22203:15,22202:36,12810:12,12809:10,12800:4|Blacksmith Hammer, Anvil
461712|Refined Hammer of the Titans|228230|1||320|340|o|0|0||12796:1,18262:10|Blacksmith Hammer, Anvil
2671|Rough Bronze Bracers|2867|1||115|145|o|0|0||2841:4|Blacksmith Hammer, Anvil
16980|Rune Edge|12779|1||285|310|o|0|0||12359:30,12799:2,12644:2,8170:4|Blacksmith Hammer, Anvil
1215507|Thick Obsidian Breastplate|235040|1||320|340|o|0|0||22203:18,22202:40,12655:12,7076:10,12364:4|Blacksmith Hammer, Anvil
16960|Thorium Greatsword|12764|1||260|285|o|0|0||12359:16,12644:2,8170:4|Blacksmith Hammer, Anvil
461718|Tranquility|227881|1||310|335|o|0|0||12655:6,12360:2,12804:4,12799:2,12361:2,12364:1|Blacksmith Hammer, Anvil
2663|Copper Bracers|2853|1|1|20|60|a|0|0||2840:2|Blacksmith Hammer, Anvil
1245287|Copper Rod|6217|1|1|10|15|a|0|0||2840:1|Blacksmith Hammer, Anvil
12260|Rough Copper Vest|10421|1|1|15|55|a|0|0||2840:4|Blacksmith Hammer, Anvil
2660|Rough Sharpening Stone|2862|1|1|15|55|a|0|0||2835:1|
3115|Rough Weightstone|3239|1|1|15|55|a|0|0||2835:1|
2662|Copper Chain Pants|2852|1|15|50|90|t|50|0||2840:4|Blacksmith Hammer, Anvil
2737|Copper Mace|2844|1|15|55|95|t|50|0||2840:6,2880:1,2589:2|Blacksmith Hammer, Anvil
2738|Copper Axe|2845|1|20|60|100|t|50|0||2840:6,2880:1,2589:2|Blacksmith Hammer, Anvil
3319|Copper Chain Boots|3469|1|20|60|100|t|50|0||2840:8|Blacksmith Hammer, Anvil
1230171|Sharpening Wheel|279944|1|20|20|20|t|100|0||2835:1,2840:1|
9983|Copper Claymore|7955|1|25|65|105|t|100|0||2840:10,2880:2,3470:1,2318:1|Blacksmith Hammer, Anvil
8880|Copper Dagger|7166|1|25|65|105|t|100|0||2840:6,2880:1,3470:1,2318:1|Blacksmith Hammer, Anvil
2739|Copper Shortsword|2847|1|25|65|105|t|50|0||2840:6,2880:1,2589:2|Blacksmith Hammer, Anvil
3320|Rough Grinding Stone|3470|1|25|45|85|t|100|0||2835:2|
3293|Copper Battle Axe|3488|1|30|70|110|t|250|0||2840:12,2880:2,774:2,3470:2,2318:2|Blacksmith Hammer, Anvil
2661|Copper Chain Belt|2851|1|30|70|110|t|100|0||2840:6|Blacksmith Hammer, Anvil
3321|Copper Chain Vest|3471|1|30|70|110|o|0|3609||2840:8,774:1,3470:2|Blacksmith Hammer, Anvil
1252229|Gemmed Copper Boots|250620|1|35|40|40|t|100|251332||2840:2,818:2,774:2,2318:4|Blacksmith Hammer, Anvil
3325|Gemmed Copper Gauntlets|3474|1|35|75|115|o|0|3610||2840:8,818:1,774:1|Blacksmith Hammer, Anvil
1252231|Glowing Copper Boots|250482|1|35|40|40|t|100|251334||2840:2,10938:4,2318:2|Blacksmith Hammer, Anvil
3323|Runed Copper Gauntlets|3472|1|35|75|115|t|100|0||2840:8,3470:2|Blacksmith Hammer, Anvil
3324|Runed Copper Pants|3473|1|35|75|115|t|200|0||2840:8,2320:3,3470:3|Blacksmith Hammer, Anvil
1252230|Strange Copper Boots|250621|1|35|40|40|t|100|251333||2840:2,10940:4,2318:2|Blacksmith Hammer, Anvil
2665|Coarse Sharpening Stone|2863|1|40|40|55|t|100|0||2836:1|
3116|Coarse Weightstone|3240|1|40|40|55|t|100|0||2836:1|
7408|Heavy Copper Maul|6214|1|40|80|120|t|300|0||2840:12,2880:2,2318:2|Blacksmith Hammer, Anvil
1252265|Acolyte's Chain Belt|250516|1|45|85|125|v|1125|251368|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2840:12,3470:4,249427:2,10940:2|Blacksmith Hammer, Anvil
1252266|Crusader's Chain Belt|250517|1|45|85|125|v|1125|251369|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2840:12,3470:4,249427:2,10938:2|Blacksmith Hammer, Anvil
1252263|Guard's Chain Belt|250514|1|45|85|125|v|1125|251366|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2840:12,3470:4,249427:2,1210:2|Blacksmith Hammer, Anvil
1252264|Protector's Chain Belt|250515|1|45|85|125|v|1125|251367|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2840:12,3470:4,249427:2,818:2|Blacksmith Hammer, Anvil
2666|Runed Copper Belt|2857|1|45|85|125|t|200|0||2840:10|Blacksmith Hammer, Anvil
3294|Thick War Axe|3489|1|45|85|125|t|500|0||2840:10,2880:2,2842:2,3470:2,2318:2|Blacksmith Hammer, Anvil
1252262|Veteran's Chain Belt|250513|1|45|85|125|v|1125|251365|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2840:12,3470:4,249427:2,5498:2|Blacksmith Hammer, Anvil
1301448|Azure Skyforged Chain|277019|1|50|55|60|v|950|276955|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:6|Blacksmith Hammer, Anvil
1301446|Azure Skyforged Wristguards|277017|1|50|55|60|v|950|276953|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:5|Blacksmith Hammer, Anvil
1301424|Cloudy Skyforged Chain|276995|1|50|55|60|v|950|276931|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:6|Blacksmith Hammer, Anvil
1301422|Cloudy Skyforged Wristguards|276993|1|50|55|60|v|950|276929|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:5|Blacksmith Hammer, Anvil
3326|Coarse Grinding Stone|3478|1|50|50|90|t|250|0||2836:2|
1302598|Rough Copper Chain Boots|277672|1|50|60|70|o|0|277673||2840:9|Blacksmith Hammer, Anvil
1301447|Azure Skyforged Gauntlets|277018|1|55|60|65|v|1100|276954|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:7|Blacksmith Hammer, Anvil
1301450|Azure Skyforged Greaves|277021|1|55|60|65|v|1100|276957|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:7|Blacksmith Hammer, Anvil
1301423|Cloudy Skyforged Gauntlets|276994|1|55|60|65|v|1100|276930|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:7|Blacksmith Hammer, Anvil
1301426|Cloudy Skyforged Greaves|276997|1|55|60|65|v|1100|276933|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:7|Blacksmith Hammer, Anvil
1301445|Azure Skyforged Chainmail|277016|1|60|65|70|v|1250|276952|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:8,2880:1|Blacksmith Hammer, Anvil
1301449|Azure Skyforged Legguards|277020|1|60|65|70|v|1250|276956|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:8,2880:1|Blacksmith Hammer, Anvil
1301421|Cloudy Skyforged Chainmail|276992|1|60|65|70|v|1250|276928|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:8,2880:1|Anvil
1301425|Cloudy Skyforged Legguards|276996|1|60|65|70|v|1250|276932|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2840:8,2880:1|Blacksmith Hammer, Anvil
2664|Runed Copper Bracers|2854|1|65|90|115|t|500|0||2840:10,3470:3|Blacksmith Hammer, Anvil
3292|Heavy Copper Broadsword|3487|1|70|110|150|t|500|0||2840:14,2880:2,818:2,2319:2|Blacksmith Hammer, Anvil
7817|Rough Bronze Boots|6350|1|70|100|130|t|200|0||2841:6,3470:6|Blacksmith Hammer, Anvil
7818|Silver Rod|6338|1|75|80|85|t|100|0||2842:1,3470:2|Blacksmith Hammer, Anvil
19666|Silver Skeleton Key|15869|2|75|75|95|t|100|0||2842:1,3470:1|Blacksmith Hammer, Anvil
1252240|Acolyte's Chain Shirt|250491|1|80|85|85|o|0|251343||2841:4,3470:2,10940:2|Blacksmith Hammer, Anvil
1252260|Acolyte's Gloves|250511|1|80|110|140|v|2000|251363|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:10,3470:4,249410:2,10940:3|Blacksmith Hammer, Anvil
3491|Big Bronze Knife|3848|1|80|110|140|t|600|0||2841:6,2880:4,3470:2,818:1,2319:1|Blacksmith Hammer, Anvil
1252351|Brass Knuckles|250602|1|80|110|140|o|0|251454||2841:6,2880:4,3470:2,1210:2,2319:1|Blacksmith Hammer, Anvil
1252241|Crusader's Chain Shirt|250492|1|80|85|85|o|0|251344||2841:4,3470:2,10938:2|Blacksmith Hammer, Anvil
1252261|Crusader's Gloves|250512|1|80|110|140|v|2000|251364|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:10,3470:4,249410:2,10938:3|Blacksmith Hammer, Anvil
1252238|Guard's Chain Shirt|250489|1|80|85|85|o|0|251341||2841:4,3470:2,1210:2|Blacksmith Hammer, Anvil
1252258|Guard's Gloves|250509|1|80|110|140|v|2000|251361|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:10,3470:4,249410:2,1210:3|Blacksmith Hammer, Anvil
1252239|Protector's Chain Shirt|250490|1|80|85|85|o|0|251342||2841:4,3470:2,818:2|Blacksmith Hammer, Anvil
1252259|Protector's Gloves|250510|1|80|110|140|v|2000|251362|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:10,3470:4,249410:2,818:3|Blacksmith Hammer, Anvil
2670|Rough Bronze Cuirass|2866|1|80|120|150|t|500|0||2841:7|Blacksmith Hammer, Anvil
2668|Rough Bronze Leggings|2865|1|80|120|150|t|300|0||2841:6|Blacksmith Hammer, Anvil
2667|Runed Copper Breastplate|2864|1|80|95|135|o|0|2881||2840:12,1210:1,3470:2|Blacksmith Hammer, Anvil
1252237|Veteran's Chain Shirt|250488|1|80|85|85|o|0|251340||2841:4,3470:2,5498:2|Blacksmith Hammer, Anvil
1252257|Veteran's Gloves|250508|1|80|110|140|v|2000|251360|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:10,3470:4,249410:2,5498:3|Blacksmith Hammer, Anvil
1252255|Acolyte's Boots|250506|1|85|115|145|v|2125|251358|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:12,3478:2,249427:4,10940:5|Blacksmith Hammer, Anvil
2740|Bronze Mace|2848|1|85|115|145|t|200|0||2841:6,2880:4,2319:1|Blacksmith Hammer, Anvil
1252256|Crusader's Boots|250507|1|85|115|145|v|2125|251359|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:12,3478:2,249427:4,10938:5|Blacksmith Hammer, Anvil
1252253|Guard's Boots|250504|1|85|115|145|v|2125|251356|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:12,3478:2,249427:4,1210:5|Blacksmith Hammer, Anvil
6517|Pearl-handled Dagger|5540|1|85|115|145|t|800|0||2841:6,3466:1,5498:2,3478:2|Blacksmith Hammer, Anvil
1252254|Protector's Boots|250505|1|85|115|145|v|2125|251357|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:12,3478:2,249427:4,818:5|Blacksmith Hammer, Anvil
3328|Rough Bronze Shoulders|3480|1|85|115|145|t|500|0||2841:5,1210:1,3478:1|Blacksmith Hammer, Anvil
1252252|Veteran's Boots|250503|1|85|115|145|v|2125|251355|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:12,3478:2,249427:4,5498:5|Blacksmith Hammer, Anvil
2741|Bronze Axe|2849|1|90|120|150|t|200|0||2841:7,2880:4,2319:1|Blacksmith Hammer, Anvil
1252245|Acolyte's Chain Leggings|250496|1|95|100|100|o|0|251348||2841:6,3478:2,10940:4|Blacksmith Hammer, Anvil
1252280|Acolyte's Silvered Chain Helm|250531|1|95|125|155|v|2375|251383|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:15,3478:6,2842:4,249427:4,10940:6|Blacksmith Hammer, Anvil
1252352|Bronze Dory|250603|1|95|125|155|o|0|251455||2841:8,2880:4,2319:1|Blacksmith Hammer, Anvil
2742|Bronze Shortsword|2850|1|95|125|155|t|200|0||2841:5,2880:4,2319:2|Blacksmith Hammer, Anvil
1252246|Crusader's Chain Leggings|250497|1|95|100|100|o|0|251349||2841:6,3478:2,10938:4|Blacksmith Hammer, Anvil
1252281|Crusader's Silvered Chain Helm|250532|1|95|125|155|v|2375|251384|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:15,3478:6,2842:4,249427:4,10938:6|Blacksmith Hammer, Anvil
1252243|Guard's Chain Leggings|250494|1|95|100|100|o|0|251346||2841:6,3478:2,1210:4|Blacksmith Hammer, Anvil
1252278|Guard's Silvered Chain Helm|250529|1|95|125|155|v|2375|251381|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:15,3478:6,2842:4,249427:4,1210:6|Blacksmith Hammer, Anvil
2672|Patterned Bronze Bracers|2868|1|95|125|155|t|500|0||2841:5,3478:2|Blacksmith Hammer, Anvil
1252244|Protector's Chain Leggings|250495|1|95|100|100|o|0|251347||2841:6,3478:2,818:4|Blacksmith Hammer, Anvil
1252279|Protector's Silvered Chain Helm|250530|1|95|125|155|v|2375|251382|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:15,3478:6,2842:4,249427:4,818:6|Blacksmith Hammer, Anvil
1252242|Veteran's Chain Leggings|250493|1|95|100|100|o|0|251345||2841:6,3478:2,5498:4|Blacksmith Hammer, Anvil
1252277|Veteran's Silvered Chain Helm|250528|1|95|125|155|v|2375|251380|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:15,3478:6,2842:4,249427:4,5498:6|Blacksmith Hammer, Anvil
9985|Bronze Warhammer|7956|1|100|155|185|t|250|0||2841:8,3466:1,2319:1|Blacksmith Hammer, Anvil
3337|Heavy Grinding Stone|3486|1|100|100|125|t|1000|0||2838:3|
2674|Heavy Sharpening Stone|2871|1|100|100|115|t|1000|0||2838:1|
3117|Heavy Weightstone|3241|1|100|100|115|t|1000|0||2838:1|
8367|Ironforge Breastplate|6731|1|100|115|155|o|0|6735||2840:16,818:2,3470:3|Blacksmith Hammer, Anvil
1252232|Sterling Silver Boots|250483|1|100|130|160|o|0|251335||2842:6,2840:2,3478:2,2319:2|Blacksmith Hammer, Anvil
9986|Bronze Greatsword|7957|1|105|135|165|t|500|0||2841:12,3466:2,2319:2|Blacksmith Hammer, Anvil
3296|Heavy Bronze Mace|3491|1|105|135|165|t|1000|0||2841:8,3466:1,1206:1,1210:1,3478:2,2319:2|Blacksmith Hammer, Anvil
3331|Silvered Bronze Boots|3482|1|105|135|165|t|500|0||2841:6,2842:1,3478:2|Blacksmith Hammer, Anvil
1252234|Sterling Silver Gauntlet|250485|1|105|135|165|o|0|251337||2842:6,2840:2,3478:2|Blacksmith Hammer, Anvil
1252233|Sterling Silver Leggings|250484|1|105|135|165|o|0|251336||2842:10,2840:3,3478:3|Blacksmith Hammer, Anvil
1252270|Acolyte's Silvered Chain Shirt|250521|1|110|140|170|v|2750|251373|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:20,3478:6,2842:5,249427:6,10940:8|Blacksmith Hammer, Anvil
9987|Bronze Battle Axe|7958|1|110|140|170|t|500|0||2841:14,3466:1,2319:2|Blacksmith Hammer, Anvil
1317962|Cracked Blacksmith Hammer|285279|1|110|115|120|v|5000|285289|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:18,2842:2,818:1|Anvil
1252271|Crusader's Silvered Chain Shirt|250522|1|110|140|170|v|2750|251374|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:20,3478:6,2842:5,249427:6,10938:8|Blacksmith Hammer, Anvil
1252268|Guard's Silvered Chain Shirt|250519|1|110|140|170|v|2750|251371|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:20,3478:6,2842:5,249427:6,1210:8|Blacksmith Hammer, Anvil
1252269|Protector's Silvered Chain Shirt|250520|1|110|140|170|v|2750|251372|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:20,3478:6,2842:5,249427:6,818:8|Blacksmith Hammer, Anvil
3333|Silvered Bronze Gauntlets|3483|1|110|140|170|t|1000|0||2841:8,2842:1,3478:2|Blacksmith Hammer, Anvil
1252235|Sterling Silver Shoulders|250486|1|110|140|170|o|0|251338||2842:6,2840:2,3478:2|Blacksmith Hammer, Anvil
1252267|Veteran's Silvered Chain Shirt|250518|1|110|140|170|v|2750|251370|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:20,3478:6,2842:5,249427:6,5498:8|Blacksmith Hammer, Anvil
2675|Shining Silver Breastplate|2870|1|120|150|180|t|1000|0||2841:20,1206:2,1705:2,5500:2,2842:4|Blacksmith Hammer, Anvil
1252250|Acolyte's Chain Helm|250501|1|125|130|130|o|0|251353||2841:8,3478:2,10940:6|Blacksmith Hammer, Anvil
1252275|Acolyte's Silvered Chain Leggings|250526|1|125|155|185|v|3125|251378|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:20,3478:8,2842:6,249427:6,10940:8|Blacksmith Hammer, Anvil
1252251|Crusader's Chain Helm|250502|1|125|130|130|o|0|251354||2841:8,3478:2,10938:6|Blacksmith Hammer, Anvil
1252276|Crusader's Silvered Chain Leggings|250527|1|125|155|185|v|3125|251379|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:20,3478:8,2842:6,249427:6,10938:8|Blacksmith Hammer, Anvil
3295|Deadly Bronze Poniard|3490|1|125|130|160|o|0|2883||2841:4,3466:1,2459:1,1210:2,3478:2,2319:2|Blacksmith Hammer, Anvil
14379|Golden Rod|11128|1|125|130|135|t|250|0||3577:1,3478:2|Blacksmith Hammer, Anvil
19667|Golden Skeleton Key|15870|2|125|125|145|t|250|0||3577:1,3486:1|Blacksmith Hammer, Anvil
1252248|Guard's Chain Helm|250499|1|125|130|130|o|0|251351||2841:8,3478:2,1210:6|Blacksmith Hammer, Anvil
1252273|Guard's Silvered Chain Leggings|250524|1|125|155|185|v|3125|251376|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:20,3478:8,2842:6,249427:6,1210:8|Blacksmith Hammer, Anvil
8768|Iron Buckle|7071|2|125|125|130|t|250|0||3575:1|Blacksmith Hammer, Anvil
1252249|Protector's Chain Helm|250500|1|125|130|130|o|0|251352||2841:8,3478:2,818:6|Blacksmith Hammer, Anvil
1252274|Protector's Silvered Chain Leggings|250525|1|125|155|185|v|3125|251377|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:20,3478:8,2842:6,249427:6,818:8|Blacksmith Hammer, Anvil
3330|Silvered Bronze Shoulders|3481|1|125|130|160|o|0|2882||2841:8,2842:2,3478:2|Blacksmith Hammer, Anvil
1252236|Sterling Silver Breastplate|250487|1|125|155|185|o|0|251339||2842:12,2840:4,3478:3|Blacksmith Hammer, Anvil
1252247|Veteran's Chain Helm|250498|1|125|130|130|o|0|251350||2841:8,3478:2,5498:6|Blacksmith Hammer, Anvil
1252272|Veteran's Silvered Chain Leggings|250523|1|125|155|185|v|3125|251375|Gor'mak@1413@H;Stondry Darkhammer@1433@A|2841:20,3478:8,2842:6,249427:6,5498:8|Blacksmith Hammer, Anvil
3506|Green Iron Leggings|3842|1|130|155|180|t|5000|0||3575:8,3486:1,2605:1|Blacksmith Hammer, Anvil
1252353|Iron Fists|250604|1|130|155|180|o|0|251456||3575:6,3466:2,3486:1,2842:2,4234:2|Blacksmith Hammer, Anvil
2673|Silvered Bronze Breastplate|2869|1|130|135|165|o|0|5578||2841:10,2842:2,3478:2,1705:1|Blacksmith Hammer, Anvil
1263041|Anvil|279988|1|140|140|140|o|0|273086||2841:5,3478:2,2319:2|
3501|Green Iron Bracers|3835|1|140|165|190|t|1000|0||3575:6,2605:1|Blacksmith Hammer, Anvil
6518|Iridescent Hammer|5541|1|140|145|175|o|0|5543||2841:10,3466:1,5500:1,3478:2,2319:2|Blacksmith Hammer, Anvil
3334|Green Iron Boots|3484|1|145|150|180|o|0|3611||3575:4,1705:2,3478:2,2605:1|Blacksmith Hammer, Anvil
3502|Green Iron Helm|3836|1|145|170|195|t|1250|0||3575:12,3864:1,2605:1|Blacksmith Hammer, Anvil
1252282|Hard Gold Cuirass|250533|1|145|170|195|o|0|251385||3577:12,3859:3,3486:2|Blacksmith Hammer, Anvil
3297|Mighty Iron Hammer|3492|1|145|150|180|o|0|3608||3575:6,3466:2,3391:1,1705:2,3478:2,2319:2|Blacksmith Hammer, Anvil
3336|Green Iron Gauntlets|3485|1|150|155|185|o|0|3612||3575:4,5498:2,3478:2,2605:1|Blacksmith Hammer, Anvil
1252283|Hard Gold Boots|250534|1|150|175|200|o|0|251386||3577:6,3859:2,3486:2,4234:2|Blacksmith Hammer, Anvil
7221|Iron Shield Spike|6042|1|150|155|185|o|0|6044||3575:6,3478:4|Blacksmith Hammer, Anvil
1252309|Justicar's Belt|250560|1|150|155|155|t|4250|251412||3575:6,3486:2,7079:2|Blacksmith Hammer, Anvil
427061|Mantle of the Second War|210773|1|150|140|160|o|0|210779||2841:20,1206:2,1705:2,5500:2,2842:4|Blacksmith Hammer, Anvil
1252305|Officer's Belt|250556|1|150|155|155|t|4250|251408||3575:6,3486:2,1529:2|Blacksmith Hammer, Anvil
1252308|Prefect's Belt|250559|1|150|155|155|t|4250|251411||3575:6,3486:2,13926:2|Blacksmith Hammer, Anvil
1252306|Sentinel's Belt|250557|1|150|155|155|t|4250|251409||3575:6,3486:2,8831:2|Blacksmith Hammer, Anvil
1252307|Warder's Belt|250558|1|150|155|155|t|4250|251410||3575:6,3486:2,7971:2|Blacksmith Hammer, Anvil
15972|Glinting Steel Dagger|12259|1|155|180|205|t|7500|0||3859:10,3466:2,1206:1,7067:1,4234:1|Blacksmith Hammer, Anvil
3508|Green Iron Hauberk|3844|1|155|180|205|t|7500|0||3575:20,3486:4,1529:2,1206:2,4255:1|Blacksmith Hammer, Anvil
12259|Silvered Bronze Leggings|10423|1|155|155|180|o|0|10424||2841:12,2842:4,3478:2|Blacksmith Hammer, Anvil
3494|Solid Iron Maul|3851|1|155|155|180|v|3000|10858|Jannos Ironwill@1417@A;Muuran@1443@H|3575:8,3466:2,3486:1,2842:4,4234:2|Blacksmith Hammer, Anvil
9813|Barbaric Iron Breastplate|7914|1|160|160|185|o|0|7979||3575:20,3486:4|Blacksmith Hammer, Anvil
9811|Barbaric Iron Shoulders|7913|1|160|160|185|o|0|7978||3575:8,5635:4,1210:2,3486:2|Blacksmith Hammer, Anvil
7223|Golden Scale Bracers|6040|1|160|185|210|t|1000|0||3859:5,3486:2|Blacksmith Hammer, Anvil
3504|Green Iron Shoulders|3840|1|160|160|185|o|0|3870||3575:7,3486:1,2605:1|Blacksmith Hammer, Anvil
1252284|Hard Gold Bracers|250535|1|160|185|210|o|0|251387||3577:6,3859:1,3486:2|Blacksmith Hammer, Anvil
3492|Hardened Iron Shortsword|3849|1|160|160|185|v|3000|12162|Jutak@1434@A;Jutak@1434@H|3575:6,3466:2,3486:1,1705:2,4234:3|Blacksmith Hammer, Anvil
1252354|Steel Spear|250605|1|160|185|210|o|0|251457||3859:10,3466:2,7069:1,3486:4,4234:1|Blacksmith Hammer, Anvil
1252285|Hard Gold Leggings|250536|1|165|190|215|o|0|251388||3577:10,3859:2,3486:2|Blacksmith Hammer, Anvil
7222|Iron Counterweight|6043|1|165|165|190|o|0|6045||3575:4,3478:2,1705:1|Blacksmith Hammer, Anvil
1252355|Iron Morningstar|250606|1|165|190|215|v|6000|251458|Gorhak@1443@A;Gorhak@1443@H|3575:14,3466:2,3486:2,3864:4,4234:2|Blacksmith Hammer, Anvil
3495|Golden Iron Destroyer|3852|1|170|170|195|o|0|3867||3575:10,3577:4,1705:2,3466:2,4234:2,3486:2|Blacksmith Hammer, Anvil
3507|Golden Scale Leggings|3843|1|170|170|195|o|0|3872||3575:10,3577:2,3486:1|Blacksmith Hammer, Anvil
439132|Golden Scale Leggings|217285|1|170|195|220|o|0|217286||3575:10,3577:2,3486:1|Blacksmith Hammer, Anvil
1252286|Hard Gold Coif|250537|1|170|195|220|o|0|251389||3577:10,3859:2,3486:2|Blacksmith Hammer, Anvil
1301534|Azure Skyforged Helm|277048|1|175|185|190|v|100000|276984|Archmage Alvareaux@1416@A|3575:18,3486:5,7909:1|Blacksmith Hammer, Anvil
1301535|Azure Skyforged Pauldrons|277049|1|175|185|190|v|100000|276985|Archmage Alvareaux@1416@A|3575:14,3486:3,7909:1|Blacksmith Hammer, Anvil
9814|Barbaric Iron Helm|7915|1|175|175|200|o|0|7980||3575:10,5637:2,5635:2|Blacksmith Hammer, Anvil
1301526|Cloudy Skyforged Helm|277040|1|175|185|190|v|100000|276976|Sutara Plainstalker@1412@H|3575:18,3486:5,5498:1|Blacksmith Hammer, Anvil
1301527|Cloudy Skyforged Pauldrons|277041|1|175|185|190|v|100000|276977|Sutara Plainstalker@1412@H|3575:14,3486:3,5498:1|Blacksmith Hammer, Anvil
3505|Golden Scale Shoulders|3841|1|175|175|200|o|0|3871||3859:6,3577:2,3486:1|Blacksmith Hammer, Anvil
439130|Golden Scale Shoulders|217283|1|175|200|225|o|0|217284||3859:6,3577:2,3486:1|Blacksmith Hammer, Anvil
1252287|Hard Gold Gauntlet|250538|1|175|200|225|v|6250|251390|Gorhak@1443@A;Gorhak@1443@H|3577:8,3859:2,3486:2|Blacksmith Hammer, Anvil
1252288|Hard Gold Pauldrons|250539|1|175|200|225|o|0|251391||3577:8,3859:2,3486:2|Blacksmith Hammer, Anvil
3493|Jade Serpentblade|3850|1|175|175|200|o|0|3866||3575:8,3466:2,3486:2,1529:2,4234:3|Blacksmith Hammer, Anvil
1252319|Justicar's Gauntlet|250570|1|175|200|225|v|4375|251422|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3859:10,3486:4,249432:4,249410:2,7079:4|Blacksmith Hammer, Anvil
1252315|Officer's Gauntlet|250566|1|175|200|225|v|4375|251418|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3859:10,3486:4,249432:4,249410:2,1529:4|Blacksmith Hammer, Anvil
1252318|Prefect's Gauntlet|250569|1|175|200|225|v|4375|251421|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3859:10,3486:4,249432:4,249410:2,13926:4|Blacksmith Hammer, Anvil
1252316|Sentinel's Gauntlet|250567|1|175|200|225|v|4375|251419|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3859:10,3486:4,249432:4,249410:2,8831:4|Blacksmith Hammer, Anvil
9920|Solid Grinding Stone|7966|1|175|175|185|t|2500|0||7912:4|
9918|Solid Sharpening Stone|7964|1|175|175|185|t|2500|0||7912:1|
9921|Solid Weightstone|7965|1|175|175|185|t|2500|0||7912:1|
9916|Steel Breastplate|7963|1|175|200|225|t|2500|0||3859:16,3486:3|Blacksmith Hammer, Anvil
14380|Truesilver Rod|11144|1|175|180|185|t|2500|0||6037:1,3486:1|Blacksmith Hammer, Anvil
19668|Truesilver Skeleton Key|15871|2|175|175|195|t|2500|0||6037:1,7966:1|Blacksmith Hammer, Anvil
1252317|Warder's Gauntlet|250568|1|175|200|225|v|4375|251420|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3859:10,3486:4,249432:4,249410:2,7971:4|Blacksmith Hammer, Anvil
9818|Barbaric Iron Boots|7916|1|180|180|205|o|0|7981||3575:12,5637:4,818:4,3486:2|Blacksmith Hammer, Anvil
11643|Golden Scale Gauntlets|9366|1|180|200|220|o|0|9367||3859:10,3577:4,3486:4,3864:1|Blacksmith Hammer, Anvil
9928|Heavy Mithril Gauntlet|7919|1|180|200|220|t|5000|0||3860:6,4338:4|Blacksmith Hammer, Anvil
9926|Heavy Mithril Shoulder|7918|1|180|200|220|t|5000|0||3860:8,4234:6|Blacksmith Hammer, Anvil
1252356|Mithril Shortsword|250607|1|180|200|220|o|0|251459||3860:8,3466:2,3486:2,1705:4,4234:2|Blacksmith Hammer, Anvil
3496|Moonsteel Broadsword|3853|1|180|180|205|v|4400|12163|Zarena Cromwind@1434@A;Zarena Cromwind@1434@H|3859:8,3466:2,3486:2,1705:3,4234:3|Blacksmith Hammer, Anvil
439128|Moonsteel Broadsword|217281|1|180|205|230|o|0|217282||3859:8,3466:2,3486:2,1705:3,4234:3|Blacksmith Hammer, Anvil
9820|Barbaric Iron Gloves|7917|1|185|185|210|o|0|7982||3575:14,3486:3,5637:2|Blacksmith Hammer, Anvil
9993|Heavy Mithril Axe|7941|1|185|210|235|t|10000|0||3860:12,3864:2,7966:1,4234:4|Blacksmith Hammer, Anvil
9933|Heavy Mithril Pants|7921|1|185|205|225|o|0|7975||3860:10,1705:2|Blacksmith Hammer, Anvil
3498|Massive Iron Axe|3855|1|185|185|210|v|4400|12164|Vharr@1434@H;Jaquilina Dramet@1434@A|3575:14,3466:2,3486:2,3577:4,4234:2|Blacksmith Hammer, Anvil
9931|Mithril Plate Pants|7920|1|185|205|225|t|5000|0||3860:12|Blacksmith Hammer, Anvil
3513|Polished Steel Boots|3846|1|185|185|210|o|0|3874||3859:8,3864:1,1705:1,3486:2|Blacksmith Hammer, Anvil
21913|Edge of Winter|17704|1|190|190|215|o|0|17706||3859:10,3829:1,7070:2,7069:2,4234:2|Blacksmith Hammer, Anvil
3503|Golden Scale Coif|3837|1|190|190|215|v|4400|6047|Krinkle Goodsteel@1446@A;Krinkle Goodsteel@1446@H|3859:8,3577:2,3486:2|Blacksmith Hammer, Anvil
439126|Golden Scale Coif|217279|1|190|215|240|o|0|217280||3859:8,3577:2,3486:2|Blacksmith Hammer, Anvil
9937|Mithril Plate Bracers|7924|1|190|210|230|v|6000|7995|Harggan@1424@A;Gharash@1435@H|3860:8,3864:2|Blacksmith Hammer, Anvil
9939|Mithril Shield Spike|7967|1|190|210|230|o|0|7976||3860:4,6037:2,7966:4|Blacksmith Hammer, Anvil
1252357|Mithril Warhammer|250608|1|190|210|230|v|7500|251460|Martha Wellsworth@2548@A;Hamur@2548@H|3860:12,3864:2,7966:1,4234:4|Blacksmith Hammer, Anvil
15973|Searing Golden Blade|12260|1|190|190|215|o|0|12261||3859:10,3577:4,7068:2,4234:2|Blacksmith Hammer, Anvil
9935|Steel Plate Helm|7922|1|190|210|230|t|5000|0||3859:14,7966:1|Blacksmith Hammer, Anvil
7224|Steel Weapon Chain|6041|1|190|190|215|o|0|6046||3859:8,3486:2,4234:4|Blacksmith Hammer, Anvil
3511|Golden Scale Cuirass|3845|1|195|195|220|o|0|3873||3859:12,3577:2,3486:4,1529:2|Blacksmith Hammer, Anvil
439124|Golden Scale Cuirass|217277|1|195|220|245|o|0|217278||3859:12,3577:2,3486:4,1529:2|Blacksmith Hammer, Anvil
1317963|Mithril Blacksmith Hammer|285280|1|195|200|205|v|5000|285290|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3860:10,3577:2,7910:1|Anvil
1252358|Mithril Claws|250609|1|195|215|235|o|0|251461||3860:8,1529:1,7966:1,4234:2|Blacksmith Hammer, Anvil
1252359|Mithril Claymore|250610|1|195|215|235|o|0|251462||3860:16,3577:6,7966:2,4234:4|Blacksmith Hammer, Anvil
9950|Ornate Mithril Gloves|7927|1|195|215|235|o|0|7984||3860:10,4338:6,6037:1,7966:1|Blacksmith Hammer, Anvil
9945|Ornate Mithril Pants|7926|1|195|215|235|o|0|7983||3860:12,6037:1,7966:1,7909:1|Blacksmith Hammer, Anvil
1252289|Shining Mithril Breastplate|250540|1|195|215|235|o|0|251392||3860:8,6037:9,3486:2,7971:2|Blacksmith Hammer, Anvil
1252290|Shining Mithril Pauldrons|250541|1|195|215|235|o|0|251393||3860:6,6037:3,3486:2,4304:2|Blacksmith Hammer, Anvil
3497|Frost Tiger Blade|3854|1|200|200|225|o|0|3868||3859:8,3466:2,3486:2,1529:2,3829:1,4234:4|Blacksmith Hammer, Anvil
3515|Golden Scale Boots|3847|1|200|200|225|o|0|3875||3859:10,3577:4,3486:4,3864:1|Blacksmith Hammer, Anvil
439122|Golden Scale Boots|217275|1|200|225|250|o|0|217276||3859:10,3577:4,3486:4,3864:1|Blacksmith Hammer, Anvil
11454|Inlaid Mithril Cylinder|9060|1|200|200|225|o|0|10713||3860:5,3577:1,6037:1|Blacksmith Hammer, Anvil
1252299|Justicar's Boots|250550|1|200|205|205|o|0|251402||3859:4,3486:4,7079:4|Blacksmith Hammer, Anvil
435910|Low-Background Truesilver Plates|213376|1|200|200|220|o|0|215384||6037:1,213373:5|Blacksmith Hammer, Anvil
1252295|Officer's Boots|250546|1|200|205|205|o|0|251398||3859:4,3486:4,1529:4|Blacksmith Hammer, Anvil
9952|Ornate Mithril Shoulders|7928|1|200|220|240|o|0|7985||3860:12,6037:1,4304:6|Blacksmith Hammer, Anvil
1252298|Prefect's Boots|250549|1|200|205|205|o|0|251401||3859:4,3486:4,13926:4|Blacksmith Hammer, Anvil
1252296|Sentinel's Boots|250547|1|200|205|205|o|0|251399||3859:4,3486:4,8831:4|Blacksmith Hammer, Anvil
3500|Shadow Crescent Axe|3856|1|200|200|225|o|0|3869||3859:10,3466:2,3486:3,3864:2,3824:1,4234:3|Blacksmith Hammer, Anvil
1252291|Shining Mithril Boots|250542|1|200|220|240|o|0|251394||3860:4,6037:3,3486:2,4304:4|Blacksmith Hammer, Anvil
9954|Truesilver Gauntlets|7938|1|200|220|240|t|9000|0||3860:10,6037:8,7909:3,3864:3,5966:1,7966:2|Blacksmith Hammer, Anvil
1252297|Warder's Boots|250548|1|200|205|205|o|0|251400||3859:4,3486:4,7971:4|Blacksmith Hammer, Anvil
10001|Big Black Mace|7945|1|205|230|255|t|15000|0||3860:16,7971:1,1210:4,7966:1,4304:2|Blacksmith Hammer, Anvil
439120|Golden Scale Gauntlets|217273|1|205|225|245|o|0|217274||3859:10,3577:4,3486:4,3864:1|Blacksmith Hammer, Anvil
9959|Heavy Mithril Breastplate|7930|1|205|225|245|t|15000|0||3860:16|Blacksmith Hammer, Anvil
9961|Mithril Coif|7931|1|205|225|245|t|15000|0||3860:10,4338:6|Blacksmith Hammer, Anvil
9957|Orcish War Leggings|7929|1|205|225|245|o|0|7994||3860:12,7067:1|Blacksmith Hammer, Anvil
9968|Heavy Mithril Boots|7933|1|210|230|250|t|20000|0||3860:14,4304:4|Blacksmith Hammer, Anvil
1252329|Justicar's Pauldrons|250580|1|210|230|250|v|5250|251432|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3860:20,7966:2,249432:6,249410:4,7079:8,11139:1|Blacksmith Hammer, Anvil
9966|Mithril Plate Shoulders|7932|1|210|230|250|o|0|7991||3860:14,4304:4,3864:4|Blacksmith Hammer, Anvil
9964|Mithril Spurs|7969|1|210|230|250|o|0|7989||3860:4,7966:3|Blacksmith Hammer, Anvil
1252360|Mithril Stiletto|250611|1|210|230|250|o|0|251463||3860:16,1210:6,3577:2,7966:1|Blacksmith Hammer, Anvil
1252325|Officer's Pauldrons|250576|1|210|230|250|v|5250|251428|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3860:20,7966:2,249432:6,249410:4,1529:8,11139:1|Blacksmith Hammer, Anvil
9979|Ornate Mithril Boots|7936|1|210|240|260|o|0|0||3860:14,6037:2,4304:4,7966:1,7909:1|Blacksmith Hammer, Anvil
9972|Ornate Mithril Breastplate|7935|1|210|235|255|o|0|0||3860:16,6037:6,7077:1,7966:1|Blacksmith Hammer, Anvil
9980|Ornate Mithril Helm|7937|1|210|240|260|o|0|0||3860:16,6037:2,7971:1,7966:1|Blacksmith Hammer, Anvil
1252328|Prefect's Pauldrons|250579|1|210|230|250|v|5250|251431|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3860:20,7966:2,249432:6,249410:4,13926:8,11139:1|Blacksmith Hammer, Anvil
1252326|Sentinel's Pauldrons|250577|1|210|230|250|v|5250|251429|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3860:20,7966:2,249432:6,249410:4,8831:8,11139:1|Blacksmith Hammer, Anvil
10003|The Shatterer|7954|1|210|235|260|t|13500|0||3860:24,7075:4,6037:6,3864:5,1529:5,7966:4,4304:4|Blacksmith Hammer, Anvil
1252327|Warder's Pauldrons|250578|1|210|230|250|v|5250|251430|Gor'mak@1413@H;Stondry Darkhammer@1433@A|3860:20,7966:2,249432:6,249410:4,7971:8,11139:1|Blacksmith Hammer, Anvil
1252361|Charged Mithril Battleaxe|250612|1|215|235|255|o|0|251464||3860:20,7082:6,7966:4,4234:4|Blacksmith Hammer, Anvil
1252292|Shining Mithril Helm|250543|1|215|235|255|o|0|251395||3860:8,6037:9,3486:2,7075:1|Blacksmith Hammer, Anvil
9995|Blue Glittering Axe|7942|1|220|220|245|o|0|7992||3860:16,7909:2,7966:1,4304:4|Blacksmith Hammer, Anvil
9970|Heavy Mithril Helm|7934|1|220|230|250|o|0|7990||3860:14,7909:1|Blacksmith Hammer, Anvil
10007|Phantom Blade|7961|1|220|245|270|t|13500|0||3860:28,7081:6,6037:8,3823:2,7909:6,7966:4,4304:2|Blacksmith Hammer, Anvil
1252294|Shining Mithril Gauntlet|250545|1|220|240|260|o|0|251397||3860:5,6037:6,3486:2,7909:2|Blacksmith Hammer, Anvil
1252293|Shining Mithril Pants|250544|1|220|240|260|o|0|251396||3860:6,6037:9,3486:2,7075:1|Blacksmith Hammer, Anvil
9974|Truesilver Breastplate|7939|1|220|240|260|t|9000|0||3860:12,6037:24,7910:4,7971:4,7966:2|Blacksmith Hammer, Anvil
10011|Blight|7959|1|225|250|275|t|13500|0||3860:28,7972:10,6037:10,7966:6,4304:6|Blacksmith Hammer, Anvil
16639|Dense Grinding Stone|12644|1|225|230|235|t|10000|0||12365:4|
16641|Dense Sharpening Stone|12404|1|225|230|235|t|10000|0||12365:1|
16640|Dense Weightstone|12643|1|225|230|235|t|10000|0||12365:1|
1252334|Justicar's Wristguards|250585|1|225|250|275|v|5625|251437|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:16,7966:2,249432:6,249410:4,7079:6,11139:1|Blacksmith Hammer, Anvil
1252330|Officer's Wristguards|250581|1|225|250|275|v|5625|251433|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:16,7966:2,249432:6,249410:4,1529:6,11139:1|Blacksmith Hammer, Anvil
1252333|Prefect's Wristguards|250584|1|225|250|275|v|5625|251436|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:16,7966:2,249432:6,249410:4,13926:6,11139:1|Blacksmith Hammer, Anvil
435906|Reflective Truesilver Braincage|215167|1|225|225|235|o|0|215383||3860:25,213376:4,213379:2,213383:1|Blacksmith Hammer, Anvil
1252331|Sentinel's Wristguards|250582|1|225|250|275|v|5625|251434|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:16,7966:2,249432:6,249410:4,8831:6,11139:1|Blacksmith Hammer, Anvil
435908|Tempered Interference-Negating Helmet|215161|1|225|225|235|o|0|215155||3860:25,213376:4,213379:1,213369:2|Blacksmith Hammer, Anvil
16642|Thorium Armor|12405|1|225|245|265|o|0|12682||12359:16,12361:1,11188:4|Blacksmith Hammer, Anvil
16643|Thorium Belt|12406|1|225|245|265|o|0|12683||12359:12,11186:4|Blacksmith Hammer, Anvil
1252332|Warder's Wristguards|250583|1|225|250|275|v|5625|251435|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:16,7966:2,249432:6,249410:4,7971:6,11139:1|Blacksmith Hammer, Anvil
9997|Wicked Mithril Blade|7943|1|225|225|250|o|0|8029||3860:14,6037:4,7966:1,4304:2|Blacksmith Hammer, Anvil
16644|Thorium Bracers|12408|1|230|250|270|o|0|12684||12359:12,11184:4|Blacksmith Hammer, Anvil
16645|Radiant Belt|12416|1|235|255|275|o|0|12685||12359:10,7077:2|Blacksmith Hammer, Anvil
10015|Truesilver Champion|7960|1|235|260|285|t|13500|0||3860:30,6037:16,7910:6,7081:4,7966:8,4304:6|Blacksmith Hammer, Anvil
1252336|Blessed Plate Boots|250587|1|240|260|280|o|0|251439||12359:24,12361:1,8170:6|Blacksmith Hammer, Anvil
1252335|Blessed Plate Pauldrons|250586|1|240|260|280|o|0|251438||12359:20,12361:1,8170:6|Blacksmith Hammer, Anvil
15292|Dark Iron Pulverizer|11608|1|240|260|280|o|0|11610||11371:18,7077:4|Blacksmith Hammer, Black Anvil
10005|Dazzling Mithril Rapier|7944|1|240|240|265|o|0|7993||3860:14,7909:1,1705:2,1206:2,7966:1,4338:2|Blacksmith Hammer, Anvil
16647|Imperial Plate Belt|12424|1|240|260|280|o|0|12688||12359:22,8170:6,7909:1|Blacksmith Hammer, Anvil
16646|Imperial Plate Shoulders|12428|1|240|260|280|o|0|12687||12359:24,8170:6,3864:2|Blacksmith Hammer, Anvil
1252314|Justicar's Sabatons|250565|1|240|260|280|v|6000|251417|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:20,7966:3,249432:4,249410:4,7079:6,249427:4|Blacksmith Hammer, Anvil
1252310|Officer's Sabatons|250561|1|240|260|280|v|6000|251413|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:20,7966:3,249432:4,249410:4,1529:6,249427:4|Blacksmith Hammer, Anvil
1252313|Prefect's Sabatons|250564|1|240|260|280|v|6000|251416|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:20,7966:3,249432:4,249410:4,13926:6,249427:4|Blacksmith Hammer, Anvil
1252311|Sentinel's Sabatons|250562|1|240|260|280|v|6000|251414|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:20,7966:3,249432:4,249410:4,8831:6,249427:4|Blacksmith Hammer, Anvil
1252312|Warder's Sabatons|250563|1|240|260|280|v|6000|251415|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:20,7966:3,249432:4,249410:4,7971:6,249427:4|Blacksmith Hammer, Anvil
1252337|Blessed Plate Gauntlet|250588|1|245|265|285|o|0|251440||12359:20,12361:2|Blacksmith Hammer, Anvil
15293|Dark Iron Mail|11606|1|245|265|285|o|0|11614||11371:10,7077:2|Blacksmith Hammer, Black Anvil
16649|Imperial Plate Bracers|12425|1|245|265|285|o|0|12690||12359:20,7910:1|Blacksmith Hammer, Anvil
16648|Radiant Breastplate|12415|1|245|265|285|o|0|12689||12359:18,7077:2,7910:1|Blacksmith Hammer, Anvil
10009|Runed Mithril Hammer|7946|1|245|245|270|o|0|8028||3860:18,7075:2,7966:1,4304:4|Blacksmith Hammer, Anvil
20201|Arcanite Rod|16206|1|250|250|260|t|10000|0||12360:3,12644:1|Blacksmith Hammer, Anvil
19669|Arcanite Skeleton Key|15872|2|250|250|260|t|10000|0||12360:1,12644:1|Blacksmith Hammer, Anvil
15294|Dark Iron Sunderer|11607|1|250|270|290|o|0|11611||11371:26,7077:4|Blacksmith Hammer, Black Anvil
1252304|Justicar's Gloves|250555|1|250|255|255|o|0|251407||12359:8,7966:4,7079:4|Blacksmith Hammer, Anvil
1252324|Justicar's Waistguard|250575|1|250|270|290|v|6250|251427|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:24,7966:4,249432:6,249410:6,7079:10|Blacksmith Hammer, Anvil
1252300|Officer's Gloves|250551|1|250|255|255|o|0|251403||12359:8,7966:4,1529:4|Blacksmith Hammer, Anvil
1252320|Officer's Waistguard|250571|1|250|270|290|v|6250|251423|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:24,7966:4,249432:6,249410:6,1529:10|Blacksmith Hammer, Anvil
1252303|Prefect's Gloves|250554|1|250|255|255|o|0|251406||12359:8,7966:4,13926:4|Blacksmith Hammer, Anvil
1252323|Prefect's Waistguard|250574|1|250|270|290|v|6250|251426|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:24,7966:4,249432:6,249410:6,13926:10|Blacksmith Hammer, Anvil
1224635|Scarlet Soldier's Protectors|238291|1|250|260|305|o|0|238325||12359:16|Blacksmith Hammer, Radiant Forge
1224637|Scarlet Soldier's Waistguard|238293|1|250|260|305|o|0|238327||12811:1,12359:20|Blacksmith Hammer, Radiant Forge
1252301|Sentinel's Gloves|250552|1|250|255|255|o|0|251404||12359:8,7966:4,8831:4|Blacksmith Hammer, Anvil
1252321|Sentinel's Waistguard|250572|1|250|270|290|v|6250|251424|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:24,7966:4,249432:6,249410:6,8831:10|Blacksmith Hammer, Anvil
1252363|Thorium Cestus|250614|1|250|270|290|v|6250|251466|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:20,251291:8,7082:4,249726:10,12644:1|Blacksmith Hammer, Anvil
1252362|Thorium Greatmace|250613|1|250|270|290|v|6250|251465|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:30,251291:4,7076:4,249726:10,12644:2|Blacksmith Hammer, Anvil
16651|Thorium Shield Spike|12645|1|250|270|290|o|0|12692||12359:4,12644:4,7076:2|Blacksmith Hammer, Anvil
1252302|Warder's Gloves|250553|1|250|255|255|o|0|251405||12359:8,7966:4,7971:4|Blacksmith Hammer, Anvil
1252322|Warder's Waistguard|250573|1|250|270|290|v|6250|251425|Gor'mak@1413@H;Stondry Darkhammer@1433@A|12359:24,7966:4,249432:6,249410:6,7971:10|Blacksmith Hammer, Anvil
1252339|Blessed Plate Bracers|250590|1|255|275|295|o|0|251442||12359:16,12361:1|Blacksmith Hammer, Anvil
15295|Dark Iron Shoulders|11605|1|255|275|295|o|0|11615||11371:6,7077:1|Blacksmith Hammer, Black Anvil
10013|Ebon Shiv|7947|1|255|255|280|v|10000|8030|Magnus Frostwake@1422@A;Magnus Frostwake@1422@H|3860:12,6037:6,7910:2,7966:1,4304:2|Blacksmith Hammer, Anvil
1252338|Imperial Plate Gauntlets|250589|1|255|275|295|o|0|251441||12359:24,7910:1|Blacksmith Hammer, Anvil
16652|Thorium Boots|12409|1|255|275|295|o|0|12693||12359:20,8170:8,11185:4|Blacksmith Hammer, Anvil
16653|Thorium Helm|12410|1|255|275|295|o|0|12694||12359:24,7910:1,11188:4|Blacksmith Hammer, Anvil
15296|Dark Iron Plate|11604|1|260|280|300|o|0|11612||11371:20,7077:8|Blacksmith Hammer, Black Anvil
16667|Demon Forged Breastplate|12628|1|260|280|300|o|0|12696||12359:40,12662:10,12361:4,7910:4|Blacksmith Hammer, Anvil
16654|Radiant Gloves|12418|1|260|280|300|o|0|12695||12359:18,7077:4|Blacksmith Hammer, Anvil
1224636|Scarlet Soldier's Grips|238292|1|260|270|305|o|0|238326||12811:1,12359:20|Blacksmith Hammer, Radiant Forge
1224639|Scarlet Soldier's Stompers|238295|1|260|270|305|o|0|238329||12811:1,12359:20|Blacksmith Hammer, Radiant Forge
1252364|Thorium Poleaxe|250615|1|260|280|305|o|0|251467||12359:20,251291:6,249726:10,12803:4,8170:4|Blacksmith Hammer, Anvil
16660|Dawnbringer Shoulders|12625|1|265|285|305|v|22000|12698|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|12359:20,12360:4,12364:2,7080:2|Blacksmith Hammer, Anvil
16655|Fiery Plate Gauntlets|12631|1|265|285|305|o|0|12699||12359:20,12655:6,7078:2,7910:4|Blacksmith Hammer, Anvil
23632|Girdle of the Dawn|19051|1|265|285|305|v|22000|19203|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|12359:8,6037:6,12811:1|Blacksmith Hammer, Anvil
16656|Radiant Boots|12419|1|265|285|305|o|0|12697||12359:14,7077:4|Blacksmith Hammer, Anvil
1317964|Arcanite Blacksmith Hammer|285281|1|270|275|280|v|5000|285291|Gor'mak@1413@H;Stondry Darkhammer@1433@A|11371:4,12360:1,12361:1|Anvil
1252341|Blessed Plate Belt|250592|1|270|290|310|o|0|251444||12359:18,12361:1,7071:1,8170:6|Blacksmith Hammer, Anvil
1252340|Blessed Plate Leggings|250591|1|270|290|310|o|0|251443||12359:40,12361:2|Blacksmith Hammer, Anvil
1252365|Bold Dirk|250616|1|270|290|310|v|100000|251468|Pexmit@2482@A;Pexmit@2482@H|12359:30,7082:4,249726:10,8170:4|Blacksmith Hammer, Anvil
20874|Dark Iron Bracers|17014|1|270|290|310|v|70000|17051||11371:4,17010:2,17011:2|Blacksmith Hammer, Black Anvil
20872|Fiery Chain Girdle|16989|1|270|290|310|v|90000|17049||11371:6,17010:3,17011:3|Blacksmith Hammer, Black Anvil
16657|Imperial Plate Boots|12426|1|270|290|310|o|0|12700||12359:34,7910:1,7909:1|Blacksmith Hammer, Anvil
16658|Imperial Plate Helm|12427|1|270|290|310|o|0|12701||12359:34,7910:2|Blacksmith Hammer, Anvil
16659|Radiant Circlet|12417|1|270|290|310|o|0|12702||12359:18,7077:4|Blacksmith Hammer, Anvil
1224638|Scarlet Soldier's Legplates|238294|1|270|280|305|o|0|238328||12938:1,12811:1,12359:20|Blacksmith Hammer, Radiant Forge
1252342|Blessed Plate Helm|250593|1|275|295|315|o|0|251445||12359:30,12361:2|Blacksmith Hammer, Anvil
16970|Dawn's Edge|12774|1|275|275|300|o|0|12821||12359:30,12655:4,7910:4,12361:4,12644:2,8170:4|Blacksmith Hammer, Anvil
16663|Imperial Plate Chest|12422|1|275|295|315|o|0|12705||12359:40,7910:2|Blacksmith Hammer, Anvil
16969|Ornate Thorium Handaxe|12773|1|275|275|300|v|16000|12819|Magnus Frostwake@1422@A;Magnus Frostwake@1422@H|12359:20,12799:2,12644:2,8170:4|Blacksmith Hammer, Anvil
16665|Runic Plate Boots|12611|1|275|295|315|o|0|12707||12359:20,12360:2,2842:10|Blacksmith Hammer, Anvil
16664|Runic Plate Shoulders|12610|1|275|295|315|o|0|12706||12359:20,12360:2,3577:6|Blacksmith Hammer, Anvil
16662|Thorium Leggings|12414|1|275|295|315|o|0|12704||12359:26,11186:4|Blacksmith Hammer, Anvil
16978|Blazing Rapier|12777|1|280|280|305|o|0|12825||12655:10,7078:4,7077:4,12800:2,12644:2|Blacksmith Hammer, Anvil
1252343|Blessed Plate Chest|250594|1|280|300|320|o|0|251446||12359:36,12361:2|Blacksmith Hammer, Anvil
16973|Enchanted Battlehammer|12776|1|280|280|305|o|0|12824||12359:20,12655:6,12364:2,12804:4,8170:4|Blacksmith Hammer, Anvil
461733|Finely-Enchanted Battlehammer|227880|1|280|305|330|o|0|228311||12359:20,12655:6,12364:2,12804:4,8170:4|Blacksmith Hammer, Anvil
16971|Huge Thorium Battleaxe|12775|1|280|280|305|v|20000|12823|Magnus Frostwake@1422@A;Magnus Frostwake@1422@H|12359:40,12644:6,8170:6|Blacksmith Hammer, Anvil
1224633|Scarlet Soldier's Chestplate|238290|1|280|285|305|o|0|238324||12938:1,12811:1,12359:24|Blacksmith Hammer, Radiant Forge
1224631|Scarlet Soldier's Helmet|238288|1|280|285|305|o|0|238322||12938:1,12811:2,12359:24|Blacksmith Hammer, Radiant Forge
1224632|Scarlet Soldier's Spaulders|238289|1|280|285|305|o|0|238323||12811:1,12359:20|Blacksmith Hammer, Radiant Forge
1297141|Clutchlord's Grips|275625|1|285|290|295|v|75000|275601|Vargus@1451@A;Vargus@1451@H|12359:7,12655:5,7076:3,18567:1|Blacksmith Hammer, Master Forge
1297138|Goregasher Grips|275622|1|285|290|295|v|75000|275598|Vargus@1451@A;Vargus@1451@H|12359:7,12655:5,7078:3,18567:1|Blacksmith Hammer, Master Forge
16983|Serenity|12781|1|285|285|310|o|0|12827||12655:6,12360:2,12804:4,12799:2,12361:2,12364:1|Blacksmith Hammer, Anvil
461667|Tempered Dark Iron Plate|227871|1|285|305|325|o|0|227901||11371:20,7077:8|Blacksmith Hammer, Black Anvil
1297142|Clutchlord's Support|275626|1|290|295|300|v|75000|275602|Vargus@1451@A;Vargus@1451@H|12359:11,12655:5,7076:3,18567:1|Blacksmith Hammer, Master Forge
16985|Corruption|12782|1|290|290|315|o|0|12830||12359:40,12360:2,12662:16,12808:8,12361:2,12644:2,8170:4|Blacksmith Hammer, Anvil
461651|Fiery Plate Gauntlets of the Hidden Technique|227865|1|290|310|330|o|0|227909||12359:20,12655:6,7078:2,7910:4|Blacksmith Hammer, Anvil
1297139|Goregasher Support|275623|1|290|295|300|v|75000|275599|Vargus@1451@A;Vargus@1451@H|12359:11,12655:5,7078:3,18567:1|Blacksmith Hammer, Master Forge
16984|Volcanic Hammer|12792|1|290|290|315|o|0|12828||12359:30,7077:4,7910:4,8170:4|Blacksmith Hammer, Anvil
1297143|Clutchlord's Stompers|275627|1|295|295|300|v|75000|275603|Vargus@1451@A;Vargus@1451@H|12359:9,12655:5,7076:3,18567:1|Blacksmith Hammer, Master Forge
1297140|Goregasher Stompers|275624|1|295|295|300|v|75000|275600|Vargus@1451@A;Vargus@1451@H|12359:9,12655:5,7078:3,18567:1|Blacksmith Hammer, Master Forge
461737|Tempest Gauntlets|227870|1|295|315|335|o|0|228313||12359:20,12655:4,7080:4,12361:4|Blacksmith Hammer, Anvil
16991|Annihilator|12798|1|300|295|315|o|0|12835||12359:40,12360:12,12808:10,12364:8,12644:2,12810:4|Blacksmith Hammer, Anvil
16990|Arcanite Champion|12790|1|300|320|340|o|0|12834||12360:15,12800:8,12811:1,12799:4,12810:8,12644:2|Blacksmith Hammer, Master Forge
16994|Arcanite Reaper|12784|1|300|320|340|o|0|12838||12360:20,12810:6,12644:2|Blacksmith Hammer, Master Forge
1306539|Azerothium Legplates|279265|1|300|310|325|o|0|279314||274030:3,251290:1,251291:18|Blacksmith Hammer, Master Forge
1252367|Bagh Nakh|250618|1|300|320|340|v|100000|251470|Meilosh@1448@A;Meilosh@1448@H|251290:10,251291:10,249726:10,7910:4,12361:4|Blacksmith Hammer, Master Forge
23638|Black Amnesty|19166|1|300|320|340|v|70000|19208||17011:3,17010:6,12360:12,11382:1,11371:4|Blacksmith Hammer, Black Anvil
27589|Black Grasp of the Destroyer|22194|1|300|320|340|o|0|22220||22203:8,22202:24,12810:8,13512:1|Blacksmith Hammer, Anvil
23639|Blackfury|19167|1|300|320|340|v|70000|19209||17011:5,17010:2,12360:16,11371:6|Blacksmith Hammer, Black Anvil
23652|Blackguard|19168|1|300|295|315|v|120000|19211||17011:6,17010:6,12360:10,11371:6,12809:12|Blacksmith Hammer, Black Anvil
24136|Bloodsoul Breastplate|19690|1|300|320|340|v|50000|19776|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|12359:20,19774:10,19726:2,7910:2|Blacksmith Hammer, Anvil
24138|Bloodsoul Gauntlets|19692|1|300|320|340|v|50000|19778|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|12359:12,19774:6,19726:2,12810:4|Blacksmith Hammer, Anvil
24137|Bloodsoul Shoulders|19691|1|300|320|340|v|50000|19777|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|12359:16,19774:8,19726:2,7910:1|Blacksmith Hammer, Anvil
1252350|Breastplate of Salvation|250601|1|300|320|340|o|0|251453||251290:12,12359:80,12361:10,12800:4,12662:20|Blacksmith Hammer, Master Forge
1252347|Champion's Legplates|250598|1|300|320|340|o|0|251450||251290:12,251291:20,7082:10,13512:2|Blacksmith Hammer, Master Forge
24399|Dark Iron Boots|20039|1|300|320|340|v|80000|20040||17011:3,17010:3,17012:4,11371:6|Blacksmith Hammer, Black Anvil
20897|Dark Iron Destroyer|17016|1|300|320|340|v|220000|17060||11371:18,17011:12,11382:2,12810:2|Blacksmith Hammer, Black Anvil
23637|Dark Iron Gauntlets|19164|1|300|320|340|v|80000|19207||17011:3,17010:5,17012:4,11371:4,11382:2|Blacksmith Hammer, Black Anvil
23636|Dark Iron Helm|19148|1|300|320|340|v|60000|19206||17011:4,17010:2,11371:4|Blacksmith Hammer, Black Anvil
20876|Dark Iron Leggings|17013|1|300|320|340|v|180000|17052||11371:16,17010:4,17011:6|Blacksmith Hammer, Black Anvil
20890|Dark Iron Reaver|17015|1|300|320|340|v|220000|17059||11371:16,17010:12,11382:2,12810:2|Blacksmith Hammer, Black Anvil
24914|Darkrune Breastplate|20550|1|300|320|340|o|0|20554||12359:20,20520:10,6037:10|Blacksmith Hammer, Anvil
24912|Darkrune Gauntlets|20549|1|300|320|340|o|0|20553||12359:12,20520:6,6037:6,12810:2|Blacksmith Hammer, Anvil
24913|Darkrune Helm|20551|1|300|320|340|o|0|20555||12359:16,20520:8,6037:8,11754:1|Blacksmith Hammer, Anvil
24139|Darksoul Breastplate|19693|1|300|320|340|v|50000|19779|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|12359:20,19774:14,12799:2|Blacksmith Hammer, Anvil
24140|Darksoul Leggings|19694|1|300|320|340|v|50000|19780|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|12359:18,19774:12,12799:2|Blacksmith Hammer, Anvil
24141|Darksoul Shoulders|19695|1|300|320|340|v|50000|19781|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|12359:16,19774:10,12799:1|Blacksmith Hammer, Anvil
1306537|Depleted Thorium Sabatons|279263|1|300|310|325|o|0|279312||274030:2,251290:1,251291:12|Blacksmith Hammer, Master Forge
23650|Ebon Hand|19170|1|300|295|315|v|120000|19210||17011:4,17010:7,12360:12,11371:8,12800:4|Blacksmith Hammer, Black Anvil
22757|Elemental Sharpening Stone|18262|1|300|275|295|o|0|18264||7067:2,12365:3|
16745|Enchanted Thorium Breastplate|12618|1|300|320|340|o|0|12727||12360:8,12655:24,7076:4,7080:4,12364:2,12800:2|Blacksmith Hammer, Master Forge
16742|Enchanted Thorium Helm|12620|1|300|320|340|o|0|12725||12360:6,12655:16,7076:6,12799:2,12800:1|Blacksmith Hammer, Master Forge
16744|Enchanted Thorium Leggings|12619|1|300|320|340|o|0|12726||12360:10,12655:20,7080:6,12361:2,12364:1|Blacksmith Hammer, Master Forge
1252344|Enriched Thorium Breastplate|250595|1|300|320|340|v|7500|251447|Gor'mak@1413@H;Stondry Darkhammer@1433@A|251290:8,251291:24,7082:4,7078:4,249726:4|Blacksmith Hammer, Master Forge
1252346|Enriched Thorium Helm|250597|1|300|320|340|v|7500|251449|Gor'mak@1413@H;Stondry Darkhammer@1433@A|251290:6,251291:16,7078:6,249726:3|Blacksmith Hammer, Master Forge
1252345|Enriched Thorium Leggings|250596|1|300|320|340|v|7500|251448|Gor'mak@1413@H;Stondry Darkhammer@1433@A|251290:10,251291:20,7082:6,249726:3|Blacksmith Hammer, Master Forge
1306536|Evergreen Shield|279262|1|300|310|325|o|0|279311||274030:2,251290:1,251291:10|Blacksmith Hammer, Master Forge
20873|Fiery Chain Shoulders|16988|1|300|320|340|v|200000|17053||11371:16,17010:4,17011:5|Blacksmith Hammer, Black Anvil
1306534|Forest Defender's Axe|279260|1|300|310|325|o|0|279309||274030:4,251290:1,251291:20|Blacksmith Hammer, Master Forge
16992|Frostguard|12797|1|300|320|340|o|0|12836||12360:18,12361:8,12800:8,7080:4,12644:2,12810:4|Blacksmith Hammer, Master Forge
1292982|Gauntlets of Glory|273945|1|300|320|330|o|0|274013||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
23633|Gloves of the Dawn|19057|1|300|320|340|v|40000|19205|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|12360:2,6037:10,12811:1|Blacksmith Hammer, Master Forge
1292984|Greaves of Glory|273947|1|300|320|330|o|0|274015||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
1306535|Greenhammer|279261|1|300|310|325|o|0|279310||274030:2,251290:1,251291:16|Blacksmith Hammer, Master Forge
16988|Hammer of the Titans|12796|1|300|320|340|o|0|12833||12359:50,12360:15,12809:4,12810:6,7076:10|Blacksmith Hammer, Master Forge
1292986|Handguards of Glory|273949|1|300|320|330|o|0|274017||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
461730|Hardened Frostguard|227887|1|300|320|340|o|0|228310||12797:1,18262:10|Blacksmith Hammer, Anvil
16995|Heartseeker|12783|1|300|320|340|o|0|12839||12360:10,12655:10,12810:2,7910:6,12800:6,12799:6,12644:4|Blacksmith Hammer, Master Forge
27585|Heavy Obsidian Belt|22197|1|300|320|340|o|0|22209||22202:14,12655:4,7076:2|Blacksmith Hammer, Master Forge
1306538|Heavy Thorium Gauntlets|279264|1|300|310|325|o|0|279313||274030:2,251290:1,251291:14|Blacksmith Hammer, Master Forge
28244|Icebane Bracers|22671|1|300|320|340|t|0|22705||22682:4,12359:12,12360:2,7080:2|Blacksmith Hammer, Icebellow Anvil
28242|Icebane Breastplate|22669|1|300|320|340|t|0|22703||22682:7,12359:16,12360:2,7080:4|Blacksmith Hammer, Icebellow Anvil
28243|Icebane Gauntlets|22670|1|300|320|340|t|0|22704||22682:5,12359:12,12360:2,7080:2|Blacksmith Hammer, Icebellow Anvil
16730|Imperial Plate Leggings|12429|1|300|300|320|o|0|12715||12359:44,7910:2|Blacksmith Hammer, Anvil
461735|Invincible Mail|227876|1|300|320|340|o|0|228312||12360:30,12655:30,12364:6,12800:6|Blacksmith Hammer, Anvil
28463|Ironvine Belt|22764|1|300|320|340|o|0|22768||12655:6,12803:2|Blacksmith Hammer, Master Forge
28461|Ironvine Breastplate|22762|1|300|320|340|o|0|22766||12655:12,19726:2,12360:2,12803:2|Blacksmith Hammer, Master Forge
28462|Ironvine Gloves|22763|1|300|320|340|o|0|22767||12655:8,19726:1,12803:2|Blacksmith Hammer, Master Forge
1306533|Ironwood Blade|279259|1|300|310|325|o|0|279308||274030:2,251290:1,251291:14|Blacksmith Hammer, Master Forge
27586|Jagged Obsidian Shield|22198|1|300|320|340|v|50000|22219||22203:8,22202:24,12655:8,7076:4|Blacksmith Hammer, Anvil
1292951|Justice Epaulets|273914|1|300|320|330|o|0|273982||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
1292946|Justice Gauntlets|273909|1|300|320|330|o|0|273977||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
1292950|Justice Gloves|273913|1|300|320|330|o|0|273981||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
1292948|Justice Greaves|273911|1|300|320|330|o|0|273979||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
1292954|Justice Handguards|273917|1|300|320|330|o|0|273985||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
1292945|Justice Leggings|273908|1|300|320|330|o|0|273976||274030:5,12360:4,251291:18,18567:1|Blacksmith Hammer, Master Forge
1292953|Justice Legguards|273916|1|300|320|330|o|0|273984||274030:5,12360:4,251291:18,18567:1|Blacksmith Hammer, Master Forge
1292949|Justice Legplates|273912|1|300|320|330|o|0|273980||274030:5,12360:4,251291:18,18567:1|Blacksmith Hammer, Master Forge
1292955|Justice Pauldrons|273918|1|300|320|330|o|0|273986||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
1292956|Justice Sabatons|273919|1|300|320|330|o|0|273987||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
1292947|Justice Spaulders|273910|1|300|320|330|o|0|273978||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
1292952|Justice Treads|273915|1|300|320|330|o|0|273983||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
1292985|Legguards of Glory|273948|1|300|320|330|o|0|274016||274030:5,12360:4,251291:18,18567:1|Blacksmith Hammer, Master Forge
1252368|Legionite Glaive|250619|1|300|320|340|v|7500|251471|Gor'mak@1413@H;Stondry Darkhammer@1433@A|251290:15,251291:8,249726:10,248820:4,248822:1|Blacksmith Hammer, Master Forge
1292981|Legplates of Glory|273944|1|300|320|330|o|0|274012||274030:5,12360:4,251291:18,18567:1|Blacksmith Hammer, Master Forge
27588|Light Obsidian Belt|22195|1|300|320|340|o|0|22214||22202:14,12810:4|Blacksmith Hammer, Anvil
16729|Lionheart Helm|12640|1|300|320|340|o|0|12717||12359:80,12360:12,8146:40,12361:10,12800:4|Blacksmith Hammer, Master Forge
1252349|Martyr's Legplates|250600|1|300|320|340|o|0|251452||251290:12,251291:20,7078:10,13511:2|Blacksmith Hammer, Master Forge
1263073|Master Forge|279955|1|300|300|300|o|0|273113||273127:1,12359:5,8170:2|
16993|Masterwork Stormhammer|12794|1|300|320|340|o|0|12837||12655:20,12364:8,12799:8,7076:6,12810:4|Blacksmith Hammer, Master Forge
23653|Nightfall|19169|1|300|295|315|v|120000|19212||17011:8,17010:5,12360:10,11371:12,12364:4|Blacksmith Hammer, Black Anvil
27590|Obsidian Mail Tunic|22191|1|300|320|340|v|80000|22221||22203:15,22202:36,12810:12,12809:10,12800:4|Blacksmith Hammer, Anvil
1292987|Pauldrons of Glory|273950|1|300|320|330|o|0|274018||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
27830|Persuader|22384|1|300|320|340|o|0|22390||12360:15,11371:10,12808:20,20520:20,15417:10,12753:2|Blacksmith Hammer, Master Forge
16725|Radiant Leggings|12420|1|300|300|320|o|0|12713||12359:20,7077:4|Blacksmith Hammer, Anvil
461669|Refined Arcanite Champion|228125|1|300|320|340|o|0|228117||12790:1,18262:10|Blacksmith Hammer, Anvil
461675|Refined Arcanite Reaper|227845|1|300|320|340|o|0|228114||12784:1,18262:10|Blacksmith Hammer, Anvil
16731|Runic Breastplate|12613|1|300|305|325|o|0|12718||12359:40,12360:2,7910:1|Blacksmith Hammer, Anvil
16726|Runic Plate Helm|12612|1|300|300|320|o|0|12714||12359:30,12360:2,6037:2,12364:1|Blacksmith Hammer, Anvil
16732|Runic Plate Leggings|12614|1|300|305|325|o|0|12719||12359:40,12360:2,7910:1|Blacksmith Hammer, Anvil
1292988|Sabatons of Glory|273951|1|300|320|330|o|0|274019||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
27832|Sageblade|22383|1|300|320|340|o|0|22389||12360:12,20725:2,13512:2,12810:4|Blacksmith Hammer, Master Forge
461743|Sageblade of the Archmagus|227850|1|300|320|340|o|0|228315||12360:12,20725:2,13512:2,12810:4|Blacksmith Hammer, Anvil
1292983|Shoulders of Glory|273946|1|300|320|330|o|0|274014||274030:3,12360:2,251291:12,18567:1|Blacksmith Hammer, Master Forge
461647|Skyrider's Masterwork Stormhammer|227886|1|300|320|340|o|0|227905||12794:1,18262:10,12360:15|Blacksmith Hammer, Anvil
1252348|Stalwart Helm|250599|1|300|320|340|o|0|251451||251290:12,12359:80,7910:10,12800:4,7971:20|Blacksmith Hammer, Master Forge
1252366|Stormcarver|250617|1|300|320|340|v|100000|251469|Meilosh@1448@A;Meilosh@1448@H|251290:20,249726:10,12644:2|Blacksmith Hammer, Master Forge
461671|Stronger-hold Gauntlets|227885|1|300|320|340|o|0|228250||12360:15,12655:20,7076:10,12361:4,12799:4|Blacksmith Hammer, Anvil
16741|Stronghold Gauntlets|12639|1|300|320|340|o|0|12720||12360:15,12655:20,7076:10,12361:4,12799:4|Blacksmith Hammer, Master Forge
21161|Sulfuron Hammer|17193|1|300|325|350|o|0|18592||17203:8,11371:20,12360:50,7078:25,11382:10,17011:10,17010:10|Blacksmith Hammer, Black Anvil
460460|Sulfuron Hammer|227684|1|300|325|350|o|0|227727||17203:8,11371:20,12360:50,7078:25,11382:10,17011:10,17010:10|Blacksmith Hammer, Black Anvil
27587|Thick Obsidian Breastplate|22196|1|300|320|340|o|0|22222||22203:18,22202:40,12655:12,7076:10,12364:4|Blacksmith Hammer, Anvil
27829|Titanic Leggings|22385|1|300|320|340|o|0|22388||12360:12,12655:20,7076:10,13510:2|Blacksmith Hammer, Master Forge
461739|Warcrest of the Great Chief|227872|1|300|320|340|o|0|228314||12359:40,12655:4,8168:60,12799:6,12364:2|Blacksmith Hammer, Anvil
16724|Whitesoul Helm|12633|1|300|310|330|o|0|12711||12359:20,12655:4,6037:6,3577:6,12800:2|Blacksmith Hammer, Master Forge
]==]
R[165] = [==[
1213734|Bramblewood Belt|234306|1||320|340|o|0|0||12810:6,12803:4,15407:2,19726:4|
1213736|Bramblewood Boots|234308|1||320|340|o|0|0||12810:6,18512:3,12803:4,15407:4,19726:6|
1213738|Bramblewood Helm|234310|1||320|340|o|0|0||12810:14,19726:7,12803:4,15407:4|
1213751|Dreamscale Breastplate|234324|1||320|340|o|0|0||12810:12,20381:6,12803:4,15407:4,14227:6|
1214303|Dreamscale Kilt|234482|1||320|340|o|0|0||12810:12,20381:6,12803:4,15407:4,14227:6|
439114|Guardian Pants|217267|1||180|200|o|0|0||4234:12,4305:2,2321:2|
462227|Honed Blue Dragonscale Leggings|227874|1||320|340|o|0|0||8170:28,15415:36,15407:2,14341:2|
19106|Onyxia Scale Breastplate|15141|1||320|340|o|0|0||8170:40,15410:12,15416:60,14341:2|Sewing Machine
1213717|Sandstalker Bracers|234294|1||320|340|o|0|0||20501:2,20498:20,18512:4,19726:4|
1213723|Sandstalker Breastplate|234298|1||320|340|o|0|0||20501:5,20498:40,18512:4,15407:4,19726:8|
1213720|Sandstalker Gauntlets|234296|1||320|340|o|0|0||20501:4,20498:30,18512:4,15407:2,19726:6|
1213726|Spitfire Bracers|234300|1||320|340|o|0|0||20500:2,20498:20,7078:2,19726:4|
1213731|Spitfire Breastplate|234304|1||320|340|o|0|0||20500:4,20498:40,7078:2,15407:4,19726:8|
1213728|Spitfire Gauntlets|234302|1||320|340|o|0|0||20500:3,20498:30,7078:2,15407:2,19726:6|
461692|Synthetic Gordok Ogre Suit|227855|1||285|295|o|0|0||8170:4,14048:2,18240:1,14341:1|
439116|Turtle Scale Breastplate|217268|1||230|250|o|0|0||4304:6,8167:12,8343:1|
2149|Handstitched Leather Boots|2302|1|1|40|70|a|0|0||2318:2,2320:1|
9059|Handstitched Leather Bracers|7277|1|1|40|70|a|0|0||2318:2,2320:3|
9058|Handstitched Leather Cloak|7276|1|1|40|70|a|0|0||2318:2,2320:1|
7126|Handstitched Leather Vest|5957|1|1|40|70|a|0|0||2318:3,2320:1|
2152|Light Armor Kit|2304|1|1|30|60|a|0|0||2318:1|
2881|Light Leather|2318|1|1|20|40|a|0|0||2934:3|
2153|Handstitched Leather Pants|2303|1|15|45|75|t|50|0||2318:4,2320:1|
1229432|Camp Tent|279978|1|20|20|20|t|100|0||2318:5|
3753|Handstitched Leather Belt|4237|1|25|55|85|t|75|0||2318:6,2320:1|
9060|Light Leather Quiver|7278|1|25|55|85|t|100|0||2318:4,2320:2|
9062|Small Leather Ammo Pouch|7279|1|25|55|85|t|100|0||2318:3,2320:4|
3816|Cured Light Hide|4231|1|30|50|70|t|50|0||783:1,4289:1|
1302604|Light Leather Reagent Bag|277715|1|30|40|50|v|150|277716|Saenorion@1457@A;Flakk@1411@H|2318:8,4231:1,2320:3|
9064|Rugged Leather Pants|7280|1|30|60|90|o|0|7288||2318:5,2320:5|
1255146|Black Whelp Slippers|252424|1|35|40|40|t|500|252761||2318:12,4231:2,7286:2|
1255145|Dark Leather Boots|252425|1|35|40|40|t|500|252762||2318:24,4231:2,4340:1|
2160|Embossed Leather Vest|2300|1|35|65|95|t|100|0||2318:8,2320:4|
5244|Kodo Hide Bag|5081|1|35|65|95|o|0|5083||5082:3,2318:4,2320:1|
1255143|Moonglow Boots|252427|1|35|40|40|t|500|252764||2318:12,4231:2,5498:1|
1255144|Murloc Scale Shoes|252426|1|35|40|40|t|500|252763||2318:12,4231:2,5784:4|
2162|Embossed Leather Cloak|2310|1|40|70|100|t|100|0||2318:5,2320:2|
3756|Embossed Leather Gloves|4239|1|40|70|100|t|150|0||2318:3,2320:2|
2163|White Leather Jerkin|2311|1|40|70|100|o|0|2407||2318:8,2320:2,2324:1|
9065|Light Leather Bracers|7281|1|45|75|105|t|150|0||2318:6,2320:4|
1301454|Azure Gustwoven Belt|277025|1|50|55|60|v|950|276961|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:5,2320:3|
1301452|Azure Gustwoven Bracers|277023|1|50|55|60|v|950|276959|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:4,2320:3|
1301458|Azure Windraveled Armguards|277029|1|50|55|60|v|950|276965|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:4,2320:3|
1301460|Azure Windraveled Strap|277031|1|50|55|60|v|950|276967|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:5,2320:3|
1301430|Cloudy Gustwoven Belt|277001|1|50|55|60|v|950|276937|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:5,2320:3|
1301428|Cloudy Gustwoven Bracers|276999|1|50|55|60|v|950|276935|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:4,2320:3|
1301434|Cloudy Windraveled Armguards|277005|1|50|55|60|v|950|276941|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:4,2320:3|
1301436|Cloudy Windraveled Strap|277007|1|50|55|60|v|950|276943|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:5,2320:3|
2161|Embossed Leather Boots|2309|1|50|80|110|t|100|0||2318:8,2320:5|
3759|Embossed Leather Pants|4242|1|50|80|110|t|200|0||4231:1,2318:6,2320:2|
2159|Fine Leather Cloak|2308|1|50|70|100|t|250|0||2318:10,2321:2|
2164|Fine Leather Gloves|2312|1|50|80|110|o|0|2408||4231:1,2318:4,2320:2|
1301456|Azure Gustwoven Boots|277027|1|55|60|65|v|1100|276963|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:6,2320:3|
1301453|Azure Gustwoven Gloves|277024|1|55|60|65|v|1100|276960|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:6,2320:4|
1301462|Azure Windraveled Footwraps|277033|1|55|60|65|v|1100|276969|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:6,2320:3|
1301459|Azure Windraveled Mitts|277030|1|55|60|65|v|1100|276966|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:6,2320:4|
1301432|Cloudy Gustwoven Boots|277003|1|55|60|65|v|1100|276939|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:6,2320:3|
1301429|Cloudy Gustwoven Gloves|277000|1|55|60|65|v|1100|276936|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:6,2320:4|
1301438|Cloudy Windraveled Footwraps|277009|1|55|60|65|v|1100|276945|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:6,2320:3|
1301435|Cloudy Windraveled Mitts|277006|1|55|60|65|v|1100|276942|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:6,2320:4|
3763|Fine Leather Belt|4246|1|55|85|115|t|300|0||2318:6,2320:2|
1301451|Azure Gustwoven Harness|277022|1|60|65|70|v|1250|276958|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:7,4231:1,2320:2|
1301455|Azure Gustwoven Trousers|277026|1|60|65|70|v|1250|276962|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:7,2320:2|
1301457|Azure Windraveled Jerkin|277028|1|60|65|70|v|1250|276964|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:7,4231:1,2320:2|
1301461|Azure Windraveled Pants|277032|1|60|65|70|v|1250|276968|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:7,2320:2|
1255142|Brawler's Leather Belt|252428|1|60|90|120|v|1500|252765|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:10,4231:2,249427:2,2320:1,1210:1|
1301427|Cloudy Gustwoven Harness|276998|1|60|65|70|v|1250|276934|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:7,4231:1,2320:2|
1301431|Cloudy Gustwoven Trousers|277002|1|60|65|70|v|1250|276938|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:7,2320:2|
1301433|Cloudy Windraveled Jerkin|277004|1|60|65|70|v|1250|276940|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:7,4231:1,2320:2|
1301437|Cloudy Windraveled Pants|277008|1|60|65|70|v|1250|276944|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2318:7,2320:2|
1255140|Defender's Leather Belt|252430|1|60|90|120|v|1500|252767|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:10,4231:2,249427:2,2320:1,2458:1|
3761|Fine Leather Tunic|4243|1|60|90|120|t|350|0||4231:3,2318:6,2320:4|
1255138|Stormrider's Leather Belt|252432|1|60|90|120|v|1500|252769|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:10,4231:2,249427:2,2320:1,249409:1|
1255139|Totemic Leather Belt|252431|1|60|90|120|v|1500|252768|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:10,4231:2,249427:2,2320:1,249410:1|
1255141|Trapper's Leather Belt|252429|1|60|90|120|v|1500|252766|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:10,4231:2,249427:2,2320:1,6470:1|
1255137|Wisdom's Leather Belt|252433|1|60|90|120|v|1500|252770|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:10,4231:2,249427:2,2320:1,5498:1|
7953|Deviate Scale Cloak|6466|1|65|95|125|v|550|6474|Kalldan Felmoon@1413@A;Kalldan Felmoon@1413@H|6470:8,4231:1,2321:1|
2158|Fine Leather Boots|2307|1|65|95|125|o|0|2406||2318:7,2320:2|
8322|Moonglow Vest|6709|1|65|90|120|o|0|6710||2318:6,4231:1,2320:4,5498:1|
6702|Murloc Scale Belt|5780|1|65|95|125|v|550|5786|Gina MacGregor@1436@A;Andrew Hilbert@1421@H|5784:8,2318:6,2321:1|
9068|Light Leather Pants|7282|1|70|100|130|t|400|0||2318:10,4231:1,2321:1|
6703|Murloc Scale Breastplate|5781|1|70|100|130|v|600|5787|Gina MacGregor@1436@A;Andrew Hilbert@1421@H|5784:12,4231:1,2318:8,2321:1|
9070|Black Whelp Cloak|7283|1|75|100|125|v|650|7289|Clyde Ranthal@1433@A|7286:12,2319:4,2321:1|
24940|Black Whelp Tunic|20575|1|75|100|125|v|1400|20576|Amy Davenport@1433@A|2319:8,7286:8,4231:1,2321:2|
1255136|Brawler's Leather Armor|252490|1|75|80|80|o|0|252771||2318:16,4231:2,1210:1|
1255130|Brawler's Leather Gloves|252494|1|75|100|125|v|1875|252777|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:12,4231:3,249427:2,2321:1,1210:2|
3817|Cured Medium Hide|4233|1|75|90|105|t|200|0||4232:1,4289:1|
2169|Dark Leather Tunic|2317|1|75|100|125|o|0|2409||2319:6,2321:1,4340:1|
1255134|Defender's Leather Armor|252434|1|75|80|80|o|0|252773||2318:16,4231:2,2458:1|
1255128|Defender's Leather Gloves|252496|1|75|100|125|v|1875|252779|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:12,4231:3,249427:2,2321:1,2458:2|
2167|Gray Leather Boots|2315|1|75|100|125|t|350|0||2319:4,2321:2,4340:1|
3762|Hillman's Leather Vest|4244|1|75|100|125|o|0|4293||4243:1,4231:2,2320:2|
2165|Medium Armor Kit|2313|1|75|90|105|t|250|0||2319:4,2320:1|
20648|Medium Leather|2319|1|75|75|85|t|500|0||2318:4|
1255132|Stormrider's Leather Armor|252492|1|75|80|80|o|0|252775||2318:16,4231:2,249409:1|
1255126|Stormrider's Leather Gloves|252498|1|75|100|125|v|1875|252781|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:12,4231:3,249427:2,2321:1,249409:2|
1255133|Totemic Leather Armor|252435|1|75|80|80|o|0|252774||2318:16,4231:2,249410:1|
1255127|Totemic Leather Gloves|252497|1|75|100|125|v|1875|252780|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:12,4231:3,249427:2,2321:1,249410:2|
1255135|Trapper's Leather Armor|252491|1|75|80|80|o|0|252772||2318:16,4231:2,6470:1|
1255129|Trapper's Leather Gloves|252495|1|75|100|125|v|1875|252778|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:12,4231:3,249427:2,2321:1,6470:2|
1255131|Wisdom's Leather Armor|252493|1|75|80|80|o|0|252776||2318:16,4231:2,5498:1|
1255125|Wisdom's Leather Gloves|252499|1|75|100|125|v|1875|252782|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:12,4231:3,249427:2,2321:1,5498:2|
7954|Deviate Scale Gloves|6467|1|80|105|130|v|1500|6475|Kalldan Felmoon@1413@A;Kalldan Felmoon@1413@H|6471:2,6470:6,2321:2|
7133|Fine Leather Pants|5958|1|80|105|130|o|0|5972||2319:8,2997:1,2321:1|
1255123|Forceful Medium Armor Kit|252437|1|80|95|110|v|500|252784|Mahu@1456@H;Saenorion@1457@A|2313:1,10940:2,2454:2|
1255124|Mystic Medium Armor Kit|252436|1|80|95|110|v|500|252783|Mahu@1456@H;Saenorion@1457@A|2313:1,10940:2,2455:2|
1255121|Brawler's Leather Boots|252439|1|85|110|135|v|2125|252786|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:14,4231:4,249427:3,2321:1,1210:3|
2168|Dark Leather Cloak|2316|1|85|110|135|t|350|0||2319:8,2321:1,4340:1|
1255119|Defender's Leather Boots|252441|1|85|110|135|v|2125|252788|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:14,4231:4,249427:3,2321:1,2458:3|
1255117|Stormrider's Leather Boots|252443|1|85|110|135|v|2125|252790|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:14,4231:4,249427:3,2321:1,249409:3|
1255118|Totemic Leather Boots|252442|1|85|110|135|v|2125|252789|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:14,4231:4,249427:3,2321:1,249410:3|
1255120|Trapper's Leather Boots|252440|1|85|110|135|v|2125|252787|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:14,4231:4,249427:3,2321:1,6470:3|
1255116|Wisdom's Leather Boots|252444|1|85|110|135|v|2125|252791|Pawani@1413@H;Daniel Stitchsong@1433@A|2318:14,4231:4,249427:3,2321:1,5498:3|
7135|Dark Leather Pants|5961|1|90|115|140|t|400|0||2319:12,4340:1,2321:1|
7955|Deviate Scale Belt|6468|1|90|115|140|o|0|6476||6471:10,6470:10,2321:2|
3765|Dark Leather Gloves|4248|1|95|140|165|o|0|7360||2312:1,4233:1,2321:1,4340:1|
3767|Hillman's Belt|4250|1|95|125|150|o|0|4294||2319:8,3383:1,2321:2|
9074|Nimble Leather Gloves|7285|1|95|120|145|t|500|0||2457:1,2319:6,2321:1|
9072|Red Whelp Gloves|7284|1|95|120|145|v|1600|7290|Wenna Silkbeard@1437@A|7287:6,2319:4,2321:1|
2166|Toughened Leather Armor|2314|1|95|120|145|t|450|0||2319:10,4231:2,2321:2|
1255109|Brawler's Leather Hood|252504|1|100|125|150|v|2500|252798|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:8,4233:2,249427:4,2321:2,1210:4|
1255115|Brawler's Leather Pants|252500|1|100|105|105|o|0|252792||2319:8,4231:4,1210:2|
3766|Dark Leather Belt|4249|1|100|125|150|t|400|0||4246:1,4233:1,2321:2,4340:1|
1255107|Defender's Leather Hood|252447|1|100|125|150|v|2500|252800|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:8,4233:2,249427:4,2321:2,2458:4|
1255113|Defender's Leather Pants|252445|1|100|105|105|o|0|252794||2319:8,4231:4,2458:2|
9145|Fletcher's Gloves|7348|1|100|125|150|t|500|0||2319:8,5116:4,2321:2|
1255105|Stormrider's Leather Hood|252506|1|100|125|150|v|2500|252802|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:8,4233:2,249427:4,2321:2,249409:4|
1255111|Stormrider's Leather Pants|252502|1|100|105|105|o|0|252796||2319:8,4231:4,249409:2|
1255106|Totemic Leather Hood|252448|1|100|125|150|v|2500|252801|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:8,4233:2,249427:4,2321:2,249410:4|
1255112|Totemic Leather Pants|252446|1|100|105|105|o|0|252795||2319:8,4231:4,249410:2|
1255108|Trapper's Leather Hood|252505|1|100|125|150|v|2500|252799|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:8,4233:2,249427:4,2321:2,6470:4|
1255114|Trapper's Leather Pants|252501|1|100|105|105|o|0|252793||2319:8,4231:4,6470:2|
1255104|Wisdom's Leather Hood|252507|1|100|125|150|v|2500|252803|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:8,4233:2,249427:4,2321:2,5498:4|
1255110|Wisdom's Leather Pants|252503|1|100|105|105|o|0|252797||2319:8,4231:4,5498:2|
3768|Hillman's Shoulders|4251|1|105|130|155|t|500|0||4233:1,2319:4,2321:1|
1255102|Brawler's Leather Tunic|252508|1|110|135|160|v|2750|252805|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:10,4233:3,249427:6,2321:3,1210:6|
1255100|Defender's Leather Tunic|252450|1|110|135|160|v|2750|252807|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:10,4233:3,249427:6,2321:3,2458:6|
9147|Earthen Leather Shoulders|7352|1|110|135|160|v|2000|7362|Zixil@1424@A;Zixil@1424@H|2319:6,7067:1,2321:2|
9146|Herbalist's Gloves|7349|1|110|135|160|v|1800|7361|Harlown Darkweave@1440@A|2319:8,3356:4,2321:2|
1255103|Hillman's Leather Boots|252449|1|110|135|160|o|0|252804||4233:1,2319:6,2321:1|
1255098|Stormrider's Leather Tunic|252510|1|110|135|160|v|2750|252809|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:10,4233:3,249427:6,2321:3,249409:6|
1255099|Totemic Leather Tunic|252451|1|110|135|160|v|2750|252808|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:10,4233:3,249427:6,2321:3,249410:6|
3770|Toughened Leather Gloves|4253|1|110|135|160|t|500|0||2319:4,4233:2,3389:2,3182:2,2321:2|
1255101|Trapper's Leather Tunic|252509|1|110|135|160|v|2750|252806|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:10,4233:3,249427:6,2321:3,6470:6|
1255097|Wisdom's Leather Tunic|252511|1|110|135|160|v|2750|252810|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:10,4233:3,249427:6,2321:3,5498:6|
3769|Dark Leather Shoulders|4252|1|115|140|165|o|0|4296||2319:12,3390:1,4340:1,2321:2|
9148|Pilferer's Gloves|7358|1|115|140|165|o|0|7363||2319:10,5373:2,2321:2|
9149|Heavy Earthen Gloves|7359|1|120|145|170|o|0|7364||2319:12,7067:2,2997:2,2321:2|
3764|Hillman's Leather Gloves|4247|1|120|145|170|t|500|0||2319:14,2321:4|
3771|Barbaric Gloves|4254|1|125|150|170|o|0|4297||4234:6,5637:2,2321:1|
1255093|Brawler's Leather Helm|252512|1|125|130|130|o|0|252814||2319:12,4233:2,1210:3|
1255087|Brawler's Leather Legguards|252516|1|125|150|170|v|3125|252820|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:12,4233:4,249427:8,2321:3,1210:8|Tanning Rack
3818|Cured Heavy Hide|4236|1|125|135|145|t|500|0||4235:1,4289:3|
1255091|Defender's Leather Helm|252455|1|125|130|130|o|0|252816||2319:12,4233:2,2458:3|
1255085|Defender's Leather Kilt|252457|1|125|150|170|v|3125|252822|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:12,4233:4,249427:8,2321:3,2458:8|Tanning Rack
3780|Heavy Armor Kit|4265|1|125|145|165|t|750|0||4234:5,2321:1|
20649|Heavy Leather|4234|1|125|125|135|t|1000|0||2319:5|
9194|Heavy Leather Ammo Pouch|7372|1|125|145|165|t|500|0||4234:8,2321:2|
23190|Heavy Leather Ball|18662|1|125|125|135|v|2000|18731|Tamar@1454@H;Bombus Finespindle@1455@A|4234:2,2321:1|
9193|Heavy Quiver|7371|1|125|145|165|t|500|0||4234:8,2321:2|
3760|Hillman's Cloak|3719|1|125|145|165|t|600|0||4234:5,2321:2|
1255089|Stormrider's Leather Helm|252514|1|125|130|130|o|0|252818||2319:12,4233:2,249409:3|
1255083|Stormrider's Leather Kilt|252518|1|125|150|170|v|3125|252824|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:12,4233:4,249427:8,2321:3,249409:8|Tanning Rack
1263031|Tanning Rack|279941|1|125|125|130|o|0|273096||2319:5,2321:3,4470:2|
1255090|Totemic Leather Helm|252456|1|125|130|130|o|0|252817||2319:12,4233:2,249410:3|
1255084|Totemic Leather Leggings|252458|1|125|150|170|v|3125|252823|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:12,4233:4,249427:8,2321:3,249410:8|Tanning Rack
1255092|Trapper's Leather Helm|252513|1|125|130|130|o|0|252815||2319:12,4233:2,6470:3|
1255086|Trapper's Leather Legguards|252517|1|125|150|170|v|3125|252821|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:12,4233:4,249427:8,2321:3,6470:8|Tanning Rack
1255088|Wisdom's Leather Helm|252515|1|125|130|130|o|0|252819||2319:12,4233:2,5498:3|
1255082|Wisdom's Leather Leggings|252519|1|125|150|170|v|3125|252825|Pawani@1413@H;Daniel Stitchsong@1433@A|2319:12,4233:4,249427:8,2321:3,5498:8|Tanning Rack
23399|Barbaric Bracers|18948|1|130|155|175|v|2000|18949|Saenorion@1457@A;Joseph Moore@1458@H|4234:8,4236:2,5498:4,4461:1,5637:4|Tanning Rack
3772|Green Leather Armor|4255|1|130|150|170|v|2000|7613|Wenna Silkbeard@1437@A;George Candarte@1417@H|4234:9,2605:2,2321:4|
1255095|Forceful Heavy Armor Kit|252453|1|135|155|175|v|2000|252812|Mahu@1456@H;Saenorion@1457@A|4265:1,11083:2,6662:2|
3774|Green Leather Belt|4257|1|135|155|175|t|1000|0||4236:1,4234:5,2321:1,2605:1,7071:1|
7147|Guardian Pants|5962|1|135|155|175|t|1000|0||4234:12,4305:2,2321:2|
1255096|Mystic Heavy Armor Kit|252452|1|135|155|175|v|2000|252811|Mahu@1456@H;Saenorion@1457@A|4265:1,11083:2,3385:2|
9195|Dusky Leather Leggings|7373|1|140|160|180|o|0|7449||4234:10,2325:1,2321:2|
4097|Raptor Hide Belt|4456|1|140|160|180|v|2500|13288|Androd Fadran@1417@A|4461:4,4234:4,2321:2|
4096|Raptor Hide Harness|4455|1|140|160|180|v|2500|13287|Tunkk@1417@H|4461:6,4234:4,2321:2|
7149|Barbaric Leggings|5963|1|145|165|185|v|650|5973|Hammon Karwn@1417@A;Keena@1417@H|4234:10,2321:2,1206:1|
3775|Guardian Belt|4258|1|145|165|185|o|0|4298||4236:2,4234:4,2321:1,7071:1|
6704|Thick Murloc Armor|5782|1|145|165|185|v|650|5788|Micha Yance@1424@A;Christoph Jeffcoat@1416@H|5785:12,4236:1,4234:10,2321:3|
7151|Barbaric Shoulders|5964|1|150|170|190|t|1200|0||4234:8,4236:1,2321:2|
9196|Dusky Leather Armor|7374|1|150|170|190|t|1500|0||4234:10,3824:1,2321:2|
9197|Green Whelp Armor|7375|1|150|170|190|o|0|7450||7392:4,4234:10,2321:2|
3773|Guardian Armor|4256|1|150|170|190|o|0|4299||4236:2,4234:12,3824:1,2321:2|
1255075|Mender's Leather Belt|252523|1|150|155|155|t|2000|252832||4234:8,4233:2,5500:1|Tanning Rack
1255081|Prowler's Leather Belt|252459|1|150|155|155|t|2000|252826||4234:8,4233:2,1529:1|Tanning Rack
1255077|Skirmisher's Leather Belt|252461|1|150|155|155|t|2000|252830||4234:8,4233:2,3864:1|Tanning Rack
1255080|Skulker's Leather Belt|252520|1|150|155|155|t|2000|252827||4234:8,4233:2,3182:1|Tanning Rack
1255076|Skycaller's Leather Belt|252522|1|150|155|155|t|2000|252831||4234:8,4233:2,7070:1|Tanning Rack
1255079|Stalker's Leather Belt|252521|1|150|155|155|t|2000|252828||4234:8,4233:2,7069:1|Tanning Rack
1255078|Warden's Leather Belt|252460|1|150|155|155|t|2000|252829||4234:8,4233:2,7067:1|Tanning Rack
9198|Frost Leather Cloak|7377|1|155|175|195|t|2000|0||4234:6,7067:2,7070:2,2321:2|
3776|Green Leather Bracers|4259|1|155|175|195|t|1200|0||4236:2,4234:6,2605:1,2321:1|
9201|Dusky Bracers|7378|1|160|180|200|t|2000|0||4234:16,2325:1,4291:2|
3778|Gem-studded Leather Belt|4262|1|160|180|200|v|3000|14635|Rikqiz@1434@A;Rikqiz@1434@H|4236:4,5500:2,1529:2,3864:1,2321:1|Tanning Rack
7153|Guardian Cloak|5965|1|160|180|200|o|0|4295||4234:14,4305:2,4291:2|
6661|Barbaric Harness|5739|1|165|185|205|t|2000|0||4234:14,2321:2,7071:1|
1294289|Centaur Hoofwarmers|274490|1|165|170|180|o|0|274491||4304:12,8343:2|
21943|Gloves of the Greatfather|17721|1|165|185|205|o|0|17722||4234:8,7067:4,4291:1|
9202|Green Whelp Bracers|7386|1|165|185|205|v|2800|7451|Saenorion@1457@A;Joseph Moore@1458@H|7392:6,4234:8,4291:2|
7156|Guardian Gloves|5966|1|165|185|205|t|2400|0||4234:4,4236:1,4291:1|
6705|Murloc Scale Bracers|5783|1|165|185|205|v|2800|5789|Blixrez Goodstitch@1434@A;Blixrez Goodstitch@1434@H|5785:16,4236:1,4234:14,4291:1|
9206|Dusky Belt|7387|1|170|190|210|t|2500|0||4234:10,4305:2,2325:2,7071:1|
439112|Guardian Belt|217265|1|170|190|210|o|0|217266||4236:2,4234:4,2321:1,7071:1|
3777|Guardian Leather Bracers|4260|1|170|190|210|o|0|4300||4234:6,4236:2,4291:1|
1301536|Azure Gustwoven Hood|277050|1|175|185|190|v|100000|276986|Archmage Alvareaux@1416@A|4234:15,4236:3,8343:1,6260:4|
1301537|Azure Gustwoven Spaulders|277051|1|175|185|190|v|100000|276987|Archmage Alvareaux@1416@A|4234:12,4236:2,8343:1,6260:3|
1301538|Azure Windraveled Cover|277052|1|175|185|190|v|100000|276988|Archmage Alvareaux@1416@A|4234:15,4236:3,8343:1,6260:4|
1301539|Azure Windraveled Drapes|277053|1|175|185|190|v|100000|276989|Archmage Alvareaux@1416@A|4234:12,4236:2,8343:1,6260:3|
3779|Barbaric Belt|4264|1|175|195|215|o|0|4301||4234:6,4236:2,4096:2,5633:1,4291:1,7071:1|
1301528|Cloudy Gustwoven Hood|277042|1|175|185|190|v|100000|276978|Sutara Plainstalker@1412@H|4234:15,4236:3,8343:1,2324:8|
1301529|Cloudy Gustwoven Spaulders|277043|1|175|185|190|v|100000|276979|Sutara Plainstalker@1412@H|4234:12,4236:2,8343:1,2324:6|
1301530|Cloudy Windraveled Cover|277044|1|175|185|190|v|100000|276980|Sutara Plainstalker@1412@H|4234:15,4236:3,8343:1,2324:8|
1301531|Cloudy Windraveled Drapes|277045|1|175|185|190|v|100000|276981|Sutara Plainstalker@1412@H|4234:12,4236:2,8343:1,2324:6|
10490|Comfortable Leather Hat|8174|1|175|195|215|o|0|8384||4234:12,4236:2,4291:2|
10482|Cured Thick Hide|8172|1|175|175|175|t|2000|0||8169:1,8150:1|
9207|Dusky Boots|7390|1|175|195|215|o|0|7452||4234:8,7428:2,3824:1,4291:2|
1255065|Mender's Leather Gloves|252530|1|175|195|215|v|4375|252842|Pawani@1413@H;Daniel Stitchsong@1433@A|4234:16,4236:2,249428:2,4291:2,5500:2,249427:1|Tanning Rack
1255071|Prowler's Leather Gloves|252524|1|175|195|215|v|4375|252836|Pawani@1413@H;Daniel Stitchsong@1433@A|4234:16,4236:2,249428:2,4291:2,1529:2,249427:1|Tanning Rack
22711|Shadowskin Gloves|18238|1|175|185|205|v|3500|18239|Rikqiz@1434@A;Rikqiz@1434@H|4304:6,7428:8,7971:2,4236:2,1210:4,8343:1|Tanning Rack
1255067|Skirmisher's Leather Gloves|252528|1|175|195|215|v|4375|252840|Pawani@1413@H;Daniel Stitchsong@1433@A|4234:16,4236:2,249428:2,4291:2,3864:2,249427:1|Tanning Rack
1255070|Skulker's Leather Gloves|252525|1|175|195|215|v|4375|252837|Pawani@1413@H;Daniel Stitchsong@1433@A|4234:16,4236:2,249428:2,4291:2,3182:2,249427:1|Tanning Rack
1255066|Skycaller's Leather Gloves|252529|1|175|195|215|v|4375|252841|Pawani@1413@H;Daniel Stitchsong@1433@A|4234:16,4236:2,249428:2,4291:2,7070:2,249427:1|Tanning Rack
1255069|Stalker's Leather Gloves|252526|1|175|195|215|v|4375|252838|Pawani@1413@H;Daniel Stitchsong@1433@A|4234:16,4236:2,249428:2,4291:2,7069:2,249427:1|Tanning Rack
9208|Swift Boots|7391|1|175|195|215|o|0|7453||4234:10,2459:2,4337:2,4291:1|
10487|Thick Armor Kit|8173|1|175|195|215|t|2000|0||4304:5,4291:1|
20650|Thick Leather|4304|1|175|175|180|t|4000|0||4234:6|
1255068|Warden's Leather Gloves|252527|1|175|195|215|v|4375|252839|Pawani@1413@H;Daniel Stitchsong@1433@A|4234:16,4236:2,249428:2,4291:2,7067:2,249427:1|Tanning Rack
10507|Nightscape Headband|8176|1|180|200|220|t|3000|0||4304:5,4291:2|
10499|Nightscape Tunic|8175|1|180|200|220|t|3000|0||4304:7,4291:2|
10509|Turtle Scale Gloves|8187|1|180|200|220|v|3500|8385|Pratt McGrubben@1444@A;Jangdor Swiftstrider@1444@H|4304:6,8167:8,8343:1|
1255073|Forceful Thick Armor Kit|252463|1|185|205|225|v|4625|252834|Pawani@1413@H;Daniel Stitchsong@1433@A|8173:1,11137:2,3391:2|
1255074|Mystic Thick Armor Kit|252462|1|185|205|225|v|3500|252833|Molkar@1443@A;Molkar@1443@H|8173:1,11137:2,3827:2|
10516|Nightscape Shoulders|8192|1|185|205|225|v|4000|8409|Jangdor Swiftstrider@1444@H;Nioma@1424@A|4304:8,4338:6,4291:3|
10518|Turtle Scale Bracers|8198|1|185|205|225|t|3500|0||4304:8,8167:12,8343:1|
10511|Turtle Scale Breastplate|8189|1|185|205|225|t|3000|0||4304:6,8167:12,8343:1|
10520|Big Voodoo Robe|8200|1|190|210|230|o|0|8386||4304:10,8151:4,8343:1|
10531|Big Voodoo Mask|8201|1|195|215|235|o|0|8387||4304:8,8151:6,8343:1|
439110|Guardian Leather Bracers|217263|1|195|215|235|o|0|217264||4234:6,4236:2,4291:1|
10533|Tough Scorpid Bracers|8205|1|195|215|235|o|0|8397||4304:10,8154:4,4291:2|
10525|Tough Scorpid Breastplate|8203|1|195|215|235|o|0|8395||4304:12,8154:12,4291:4|
10529|Wild Leather Shoulders|8210|1|195|215|235|o|0|8403||4304:10,8153:1,8172:1|
435819|Faintly Glowing Leather|213369|1|200|200|220|o|0|215367||8172:1,213370:5|
1255060|Mender's Leather Shoes|252533|1|200|205|205|o|0|252847||4234:8,4233:2,5500:2|Tanning Rack
1255008|Mender's Mail Boots|252565|1|200|205|205|o|0|252899||4234:8,4233:2,5500:2|Tanning Rack
1255064|Prowler's Leather Shoes|252465|1|200|205|205|o|0|252843||4234:8,4233:2,1529:2|Tanning Rack
14930|Quickdraw Quiver|8217|1|200|220|240|t|3600|0||4304:12,8172:1,8949:1,4291:4|
1255009|Skirmisher's Mail Boots|252564|1|200|205|205|o|0|252898||4234:8,4233:2,3864:2|Tanning Rack
1255063|Skulker's Leather Shoes|252531|1|200|205|205|o|0|252844||4234:8,4233:2,3182:2|Tanning Rack
1255061|Skycaller's Leather Shoes|252532|1|200|205|205|o|0|252846||4234:8,4233:2,7070:2|Tanning Rack
1255010|Skycaller's Mail Boots|252563|1|200|205|205|o|0|252897||4234:8,4233:2,7070:2|Tanning Rack
1255011|Stalker's Mail Boots|252562|1|200|205|205|o|0|252896||4234:8,4233:2,7069:2|Tanning Rack
14932|Thick Leather Ammo Pouch|8218|1|200|220|240|t|3600|0||4304:10,8172:1,8951:1,4291:6|
10542|Tough Scorpid Gloves|8204|1|200|220|240|o|0|8398||4304:6,8154:8,4291:2|
1255062|Warden's Leather Shoes|252466|1|200|205|205|o|0|252845||4234:8,4233:2,7067:2|Tanning Rack
10546|Wild Leather Helmet|8214|1|200|220|240|o|0|8405||4304:10,8153:2,8172:1|
10544|Wild Leather Vest|8211|1|200|220|240|o|0|8404||4304:12,8153:2,8172:1|
10621|Wolfshead Helm|8345|1|200|220|240|t|9000|0||4304:18,8368:2,8146:8,8343:4,8172:2|Tanning Rack
10630|Gauntlets of the Sea|8346|1|205|225|245|t|9000|0||4304:20,7079:8,7075:2,8172:1,8343:4|Tanning Rack
10550|Nightscape Cloak|8195|1|205|225|245|o|0|8388||4304:12,4291:4|
10548|Nightscape Pants|8193|1|205|225|245|t|4000|0||4304:14,4291:4|
439118|Turtle Scale Gloves|217270|1|205|225|245|o|0|217271||4304:6,8167:8,8343:1|
10552|Turtle Scale Helm|8191|1|205|225|245|t|4000|0||4304:14,8167:24,8343:1|
1255055|Mender's Leather Shoulders|252538|1|210|230|250|v|5250|252852|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:10,4236:3,249428:4,4291:2,5500:3,249427:2|
1255004|Mender's Mail Shoulders|252569|1|210|220|240|v|5250|252903|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:10,4236:3,249428:4,4291:2,5500:3,249427:2|Tanning Rack
10558|Nightscape Boots|8197|1|210|230|250|t|4500|0||4304:16,8343:2|
1255059|Prowler's Leather Shoulders|252534|1|210|230|250|v|5250|252848|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:10,4236:3,249428:4,4291:2,1529:3,249427:2|
1255005|Skirmisher's Mail Shoulders|252568|1|210|220|240|v|5250|252902|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:10,4236:3,249428:4,4291:2,3864:3,249427:2|Tanning Rack
1255058|Skulker's Leather Shoulders|252535|1|210|230|250|v|5250|252849|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:10,4236:3,249428:4,4291:2,3182:3,249427:2|
1255056|Skycaller's Leather Shoulders|252537|1|210|230|250|v|5250|252851|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:10,4236:3,249428:4,4291:2,7070:3,249427:2|
1255006|Skycaller's Mail Shoulders|252567|1|210|220|240|v|5250|252901|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:10,4236:3,249428:4,4291:2,7070:3,249427:2|Tanning Rack
1255007|Stalker's Mail Shoulders|252566|1|210|220|240|v|5250|252900|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:10,4236:3,249428:4,4291:2,7069:3,249427:2|Tanning Rack
10554|Tough Scorpid Boots|8209|1|210|230|250|o|0|8399||4304:12,8154:12,4291:6|
10556|Turtle Scale Leggings|8185|1|210|230|250|t|4500|0||4304:14,8167:28,8343:1|
1255057|Warden's Leather Shoulders|252536|1|210|230|250|v|5250|252850|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:10,4236:3,249428:4,4291:2,7067:3,249427:2|
10562|Big Voodoo Cloak|8216|1|215|235|255|o|0|8390||4304:14,8152:4,8343:2|
10560|Big Voodoo Pants|8202|1|215|230|250|o|0|8389||4304:10,8152:6,8343:2|
439108|Big Voodoo Robe|217261|1|215|235|255|o|0|217262||4304:10,8151:4,8343:1|
10564|Tough Scorpid Shoulders|8207|1|215|235|255|o|0|8400||4304:12,8154:16,8343:2|
439105|Big Voodoo Mask|217259|1|220|240|260|o|0|217260||4304:8,8151:6,8343:1|
10568|Tough Scorpid Leggings|8206|1|220|240|260|o|0|8401||4304:14,8154:8,8343:2|
10566|Wild Leather Boots|8213|1|220|240|260|o|0|8406||4304:14,8153:4,8172:2|
19047|Cured Rugged Hide|15407|2|225|225|235|t|5000|0||8171:1,15409:1|Tanning Rack
10650|Dragonscale Breastplate|8367|1|225|250|270|t|9000|0||4304:40,8165:30,8343:4,8172:4|Tanning Rack
10619|Dragonscale Gauntlets|8347|1|225|220|240|t|9000|0||4304:24,8165:12,8343:4,8172:2|Tanning Rack
10647|Feathered Breastplate|8349|1|225|245|265|t|9000|0||4304:40,8168:40,7971:2,8172:4,8343:4|Tanning Rack
435904|Glowing Gneuro-Linked Cowl|215166|1|225|225|235|o|0|215152||213379:1,8172:5,4291:2,213369:5|
10632|Helm of Fire|8348|1|225|245|265|t|9000|0||4304:40,7077:8,7075:4,8172:2,8343:4|Tanning Rack
1255050|Mender's Leather Bracers|252543|1|225|245|265|v|5625|252857|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:12,4236:4,249428:6,8343:2,5500:4,249427:3|
1255000|Mender's Mail Bracers|252573|1|225|220|240|v|5625|252907|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:12,4236:4,249428:6,8343:2,5500:4,249427:3|Tanning Rack
1255054|Prowler's Leather Bracers|252539|1|225|245|265|v|5625|252853|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:12,4236:4,249428:6,8343:2,1529:4,249427:3|
19058|Rugged Armor Kit|15564|1|225|225|245|t|5000|0||8170:5|
22331|Rugged Leather|8170|1|225|225|225|t|5000|0||4304:6|
1255001|Skirmisher's Mail Bracers|252572|1|225|220|240|v|5625|252906|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:12,4236:4,249428:6,8343:2,3864:4,249427:3|Tanning Rack
1255053|Skulker's Leather Bracers|252540|1|225|245|265|v|5625|252854|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:12,4236:4,249428:6,8343:2,3182:4,249427:3|
1255051|Skycaller's Leather Bracers|252542|1|225|245|265|v|5625|252856|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:12,4236:4,249428:6,8343:2,7070:4,249427:3|
1255002|Skycaller's Mail Bracers|252571|1|225|220|240|v|5625|252905|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:12,4236:4,249428:6,8343:2,7070:4,249427:3|Tanning Rack
1255003|Stalker's Mail Bracers|252570|1|225|220|240|v|5625|252904|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:12,4236:4,249428:6,8343:2,7069:4,249427:3|Tanning Rack
10570|Tough Scorpid Helm|8208|1|225|245|265|o|0|8402||4304:10,8154:20,8343:2|
1255052|Warden's Leather Bracers|252541|1|225|245|265|v|5625|252855|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:12,4236:4,249428:6,8343:2,7067:4,249427:3|
10574|Wild Leather Cloak|8215|1|225|245|265|o|0|8408||4304:16,8153:2,8172:2|
10572|Wild Leather Leggings|8212|1|225|245|265|o|0|8407||4304:16,8153:2,8172:2|
1254998|Charged Scorpid Belt|252575|1|230|250|270|o|0|252909||8170:6,15408:6,14341:1|
1254999|Supple Scorpid Boots|252574|1|230|250|270|o|0|252908||8170:12,15408:4,14341:1|
1255048|Blue Suede Shoes|252467|1|235|255|275|o|0|252859||8170:8,14341:1,6260:1|
1254965|Forceful Rugged Armor Kit|252488|1|235|235|255|v|5500|252942|Jangdor Swiftstrider@1444@H;Nioma@1424@A|15564:1,11176:2,9206:2,249429:1,248824:1|
19050|Green Dragonscale Breastplate|15045|1|235|255|275|v|12000|15726|Masat T'andr@1435@A;Masat T'andr@1435@H|8170:20,15412:25,14341:2|Tanning Rack
1255043|Mender's Leather Boots|252472|1|235|255|275|v|5875|252864|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:16,8172:2,249428:8,8343:2,5500:6,249427:4|
1254994|Mender's Mail Sabatons|252579|1|235|255|275|v|5875|252913|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:16,8172:2,249428:8,8343:2,5500:6,249427:4|
1254966|Mystic Rugged Armor Kit|252487|1|235|235|255|v|5875|252941|Pawani@1413@H;Daniel Stitchsong@1433@A|15564:1,11176:2,13444:2,249429:1,248824:1|
1255047|Prowler's Leather Boots|252468|1|235|255|275|v|5875|252860|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:16,8172:2,249428:8,8343:2,1529:6,249427:4|
1254995|Skirmisher's Mail Sabatons|252578|1|235|255|275|v|5875|252912|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:16,8172:2,249428:8,8343:2,3864:6,249427:4|
1255046|Skulker's Leather Boots|252469|1|235|255|275|v|5875|252861|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:16,8172:2,249428:8,8343:2,3182:6,249427:4|
1255044|Skycaller's Leather Boots|252471|1|235|255|275|v|5875|252863|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:16,8172:2,249428:8,8343:2,7070:6,249427:4|
1254996|Skycaller's Mail Sabatons|252577|1|235|255|275|v|5875|252911|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:16,8172:2,249428:8,8343:2,7070:6,249427:4|
1254997|Stalker's Mail Sabatons|252576|1|235|255|275|v|5875|252910|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:16,8172:2,249428:8,8343:2,7069:6,249427:4|
1255049|Tooled Leather Belt|252544|1|235|255|275|o|0|252858||8170:8,14341:1,6261:1|
1255045|Warden's Leather Boots|252470|1|235|255|275|v|5875|252862|Pawani@1413@H;Daniel Stitchsong@1433@A|4304:16,8172:2,249428:8,8343:2,7067:6,249427:4|
19049|Wicked Leather Gauntlets|15083|1|235|255|275|v|12000|15725|Leonard Porter@1422@A;Werg Thickblade@1420@H|8170:8,2325:1,14341:1|
1255041|Blue Suede Gloves|252546|1|240|260|280|o|0|252866||8170:8,14341:1,6260:1|
1254992|Charged Scorpid Helm|252581|1|240|260|280|o|0|252915||8170:4,15408:6,14341:1,7069:2|
19053|Chimeric Gloves|15074|1|240|260|280|v|12000|15729|Blimo Gadgetspring@1447@A;Blimo Gadgetspring@1447@H|8170:6,15423:6,14341:1|
19051|Heavy Scorpid Vest|15076|1|240|260|280|o|0|15727||8170:6,15408:6,14341:1|
1254993|Supple Scorpid Leggings|252580|1|240|260|280|o|0|252914||8170:9,15408:4,14341:1|
1255042|Tooled Leather Boots|252545|1|240|260|280|o|0|252865||8170:8,14341:1,6261:1|
19052|Wicked Leather Bracers|15084|1|240|260|280|o|0|15728||8170:8,2325:1,14341:1|
19060|Green Dragonscale Leggings|15046|1|245|265|285|o|0|15733||8170:20,15412:25,14341:1|
19062|Ironfeather Shoulders|15067|1|245|265|285|v|14000|15735|Gigget Zipcoil@1425@A;Gigget Zipcoil@1425@H|8170:24,15420:80,1529:2,14341:1|
19061|Living Shoulders|15061|1|245|265|285|v|14000|15734|Pratt McGrubben@1444@A;Jangdor Swiftstrider@1444@H|8170:12,12803:4,14341:1|
19055|Runic Leather Gauntlets|15091|1|245|265|285|o|0|15731||8170:10,14047:6,14341:1|
19059|Volcanic Leggings|15054|1|245|265|285|o|0|15732||8170:6,7078:1,7075:1,14341:1|
16650|Wildthorn Mail|12624|1|245|265|285|o|0|12691||8170:40,12810:2,12803:4,8153:4,12364:1,14341:1|
1254990|Charged Scorpid Shoulders|252583|1|250|270|290|o|0|252917||8170:4,15408:8,14341:1,7069:2|
19063|Chimeric Boots|15073|1|250|270|290|o|0|15737||8170:4,15423:8,14341:1|
19066|Frostsaber Boots|15071|1|250|270|290|v|16000|15740|Qia@1452@A;Qia@1452@H|8170:4,15422:6,14341:1|
19064|Heavy Scorpid Gauntlets|15078|1|250|270|290|o|0|15738||8170:6,15408:8,14341:1|
1255036|Mender's Leather Gauntlets|252551|1|250|255|255|o|0|252871||4304:16,8172:2,5500:4|
1255031|Mender's Leather Waistguard|252477|1|250|270|290|v|6250|252876|Pawani@1413@H;Daniel Stitchsong@1433@A|8170:12,8172:4,249428:10,8343:2,5500:8,249427:5|
1254982|Mender's Mail Belt|252591|1|250|270|290|v|6250|252925|Pawani@1413@H;Daniel Stitchsong@1433@A|8170:12,8172:4,249428:10,8343:2,5500:8,249427:5|
1254986|Mender's Mail Gauntlets|252587|1|250|255|255|o|0|252921||4304:16,8172:2,5500:4|
1255040|Prowler's Leather Gauntlets|252547|1|250|255|255|o|0|252867||4304:16,8172:2,1529:4|
1255035|Prowler's Leather Waistguard|252473|1|250|270|290|v|6250|252872|Pawani@1413@H;Daniel Stitchsong@1433@A|8170:12,8172:4,249428:10,8343:2,1529:8,249427:5|
19065|Runic Leather Bracers|15092|1|250|270|290|o|0|15739||8170:6,7971:1,14047:6,14341:1|
1224628|Scarlet Huntsman's Clasp|238285|1|250|260|305|o|0|238319||12811:1,15408:10|Crusader's Tanning Rack
1224626|Scarlet Huntsman's Wristguards|238283|1|250|260|305|o|0|238317||15408:8|Crusader's Tanning Rack
1224620|Scarlet Infiltrator's Belt|238277|1|250|260|305|o|0|238311||12811:1,8170:10|Crusader's Tanning Rack
1224618|Scarlet Infiltrator's Bracers|238275|1|250|260|305|o|0|238309||8170:8|Crusader's Tanning Rack
1254983|Skirmisher's Mail Belt|252590|1|250|270|290|v|6250|252924|Pawani@1413@H;Daniel Stitchsong@1433@A|8170:12,8172:4,249428:10,8343:2,3864:8,249427:5|
1254987|Skirmisher's Mail Gauntlets|252586|1|250|255|255|o|0|252920||4304:16,8172:2,3864:4|
1255039|Skulker's Leather Gauntlets|252548|1|250|255|255|o|0|252868||4304:16,8172:2,3182:4|
1255034|Skulker's Leather Waistguard|252474|1|250|270|290|v|6250|252873|Pawani@1413@H;Daniel Stitchsong@1433@A|8170:12,8172:4,249428:10,8343:2,3182:8,249427:5|
1255037|Skycaller's Leather Gauntlets|252550|1|250|255|255|o|0|252870||4304:16,8172:2,7070:4|
1255032|Skycaller's Leather Waistguard|252476|1|250|270|290|v|6250|252875|Pawani@1413@H;Daniel Stitchsong@1433@A|8170:12,8172:4,249428:10,8343:2,7070:8,249427:5|
1254984|Skycaller's Mail Belt|252589|1|250|270|290|v|6250|252923|Pawani@1413@H;Daniel Stitchsong@1433@A|8170:12,8172:4,249428:10,8343:2,7070:8,249427:5|
1254988|Skycaller's Mail Gauntlets|252585|1|250|255|255|o|0|252919||4304:16,8172:2,7070:4|
1254985|Stalker's Mail Belt|252588|1|250|270|290|v|6250|252922|Pawani@1413@H;Daniel Stitchsong@1433@A|8170:12,8172:4,249428:10,8343:2,7069:8,249427:5|
1254989|Stalker's Mail Gauntlets|252584|1|250|255|255|o|0|252918||4304:16,8172:2,7069:4|
19067|Stormshroud Pants|15057|1|250|270|290|v|16000|15741|Leonard Porter@1422@A;Werg Thickblade@1420@H|8170:16,7080:2,7082:2,14341:1|
1254991|Supple Scorpid Bracers|252582|1|250|270|290|o|0|252916||8170:7,15408:2,14341:1|
19068|Warbear Harness|15064|1|250|270|290|v|16000|15742|Meilosh@1448@A;Meilosh@1448@H|8170:28,15419:12,14341:1|
1255038|Warden's Leather Gauntlets|252549|1|250|255|255|o|0|252869||4304:16,8172:2,7067:4|
1255033|Warden's Leather Waistguard|252475|1|250|270|290|v|6250|252874|Pawani@1413@H;Daniel Stitchsong@1433@A|8170:12,8172:4,249428:10,8343:2,7067:8,249427:5|
1255029|Blue Suede Pants|252478|1|255|275|295|o|0|252878||8170:14,14341:1,6260:3,15407:1|
1254980|Charged Scorpid Bracers|252593|1|255|275|295|o|0|252927||8170:2,15408:4,14341:1,7069:2|
1254977|Charged Scorpid Gauntlets|252596|1|255|275|295|o|0|252930||8170:4,15408:8,14341:1,7069:2|
19073|Chimeric Leggings|15072|1|255|275|295|o|0|15746||8170:8,15423:8,14341:1|
19070|Heavy Scorpid Belt|15082|1|255|275|295|o|0|15743||8170:6,15408:8,14341:1|
1254979|Heavy Scorpid Boots|252594|1|255|275|295|o|0|252928||8170:6,15408:8,14341:1|
19048|Heavy Scorpid Bracers|15077|1|255|250|270|v|12000|15724|Zannok Hidepiercer@1449@A;Zannok Hidepiercer@1449@H|8170:4,15408:4,14341:1|
19072|Runic Leather Belt|15093|1|255|275|295|o|0|15745||8170:12,14047:10,14341:1|
1254978|Supple Scorpid Belt|252595|1|255|275|295|o|0|252929||8170:9,15408:6,14341:1|
1254981|Supple Scorpid Shoulders|252592|1|255|275|295|o|0|252926||8170:9,15408:6,14341:1|
1255030|Tooled Leather Armor|252552|1|255|275|295|v|100000|252877|Pexmit@2482@A;Pexmit@2482@H|8170:16,14341:1,6261:3,15407:2,13423:6|
19071|Wicked Leather Headband|15086|1|255|275|295|o|0|15744||8170:12,2325:1,14341:1|
19077|Blue Dragonscale Breastplate|15048|1|260|280|300|v|20000|15751|Blimo Gadgetspring@1447@A;Blimo Gadgetspring@1447@H|8170:28,15415:30,15407:1,14341:1|
1255026|Blue Suede Shoulders|252554|1|260|280|300|o|0|252881||8170:10,14341:1,6260:2|
1254975|Charged Scorpid Vest|252598|1|260|280|300|o|0|252932||8170:6,15408:12,14341:1,7069:2|
19074|Frostsaber Leggings|15069|1|260|280|300|o|0|15747||8170:6,15422:8,14341:1|
19075|Heavy Scorpid Leggings|15079|1|260|280|300|o|0|15748||8170:8,15408:12,14341:1|
461720|Living Green Dragonscale Breastplate|227879|1|260|280|300|o|0|228309||8170:20,15412:25,14341:2|
19078|Living Leggings|15060|1|260|280|300|o|0|15752||8170:16,12803:6,15407:1,14341:1|
1224630|Scarlet Huntsman's Boots|238287|1|260|270|305|o|0|238321||12811:1,15408:10|Crusader's Tanning Rack
1224627|Scarlet Huntsman's Handguards|238284|1|260|270|305|o|0|238318||12811:1,15408:10|Crusader's Tanning Rack
1224619|Scarlet Infiltrator's Gloves|238276|1|260|270|305|o|0|238310||12811:1,8170:10|Crusader's Tanning Rack
1224622|Scarlet Infiltrator's Shoes|238279|1|260|270|305|o|0|238313||12811:1,8170:10|Crusader's Tanning Rack
19079|Stormshroud Armor|15056|1|260|280|300|o|0|15753||8170:16,7080:3,7082:3,15407:1,14341:1|
1254976|Supple Scorpid Helm|252597|1|260|280|300|o|0|252931||8170:11,15408:10,14341:1|
1255027|Tooled Leather Gauntlets|252553|1|260|280|300|o|0|252880||8170:10,14341:1,6261:1|
19076|Volcanic Breastplate|15053|1|260|280|300|o|0|15749||8170:8,7078:1,7076:1,14341:1|
19080|Warbear Woolies|15065|1|260|280|300|v|20000|20254|Meilosh@1448@A;Meilosh@1448@H|8170:24,15419:14,14341:1|
1255028|Wicked Leather Boots|252479|1|260|280|300|o|0|252879||8170:10,14341:1,2325:1|
19085|Black Dragonscale Breastplate|15050|1|265|285|305|v|22000|15759||8170:40,15416:60,15407:1,14341:2|
1255024|Blue Suede Armor|252480|1|265|285|305|o|0|252883||8170:14,15407:2,14341:2,6260:4,15415:6|
19081|Chimeric Vest|15075|1|265|285|305|o|0|15755||8170:10,15423:10,14341:1|
23705|Dawn Treaders|19052|1|265|285|305|v|22000|19328|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|8170:30,12809:2,7080:4,15407:2,14341:2|
19084|Devilsaur Gauntlets|15063|1|265|285|305|v|22000|15758|Nergal@1449@A;Nergal@1449@H|8170:30,15417:8,14341:1|
23628|Heavy Timbermaw Belt|19043|1|265|285|305|v|22000|19202|Meilosh@1448@A;Meilosh@1448@H|8170:12,7076:3,12803:3,14341:1|
19086|Ironfeather Breastplate|15066|1|265|285|305|o|0|15760||8170:40,15420:120,1529:1,15407:1,14341:1|
23703|Might of the Timbermaw|19044|1|265|285|305|v|22000|19326|Meilosh@1448@A;Meilosh@1448@H|8170:30,12804:2,12803:4,15407:2,14341:2|
19082|Runic Leather Headband|15094|1|265|285|305|v|22000|15756|Jase Farlane@1423@A;Jase Farlane@1423@H|8170:14,14047:10,14341:1|
1255025|Tooled Leather Crown|252555|1|265|285|305|o|0|252882||8170:14,14341:1,6261:1|
19083|Wicked Leather Pants|15087|1|265|285|305|o|0|15757||8170:16,15407:1,2325:3,14341:1|
19094|Black Dragonscale Shoulders|15051|1|270|310|330|o|0|15770||8170:44,15416:45,12810:2,15407:1,14341:1|Sewing Machine
19089|Blue Dragonscale Shoulders|15049|1|270|290|310|o|0|15763||8170:28,15415:30,12810:2,15407:1,14341:1|
1255021|Blue Suede Belt|252481|1|270|290|310|o|0|252886||8170:14,14341:1,6260:2|
1254973|Charged Scorpid Leggings|252600|1|270|290|310|o|0|252934||8170:12,15408:14,14341:1,7069:2|
19087|Frostsaber Gloves|15070|1|270|290|310|o|0|15761||8170:6,15422:10,14341:1|
19088|Heavy Scorpid Helm|15080|1|270|290|310|v|25000|15762|Zannok Hidepiercer@1449@A;Zannok Hidepiercer@1449@H|8170:8,15408:12,15407:1,14341:1|
461677|Living Green Dragonscale Gauntlets|227878|1|270|300|320|o|0|228251||8170:20,15412:25,14341:1|
461649|Living Green Dragonscale Leggings|227877|1|270|290|310|o|0|227900||8170:20,15412:25,14341:1|
461665|Masterwork Volcanic Leggings|227867|1|270|290|310|o|0|227908||8170:6,7078:1,7075:1,14341:1|
1224629|Scarlet Huntsman's Legguards|238286|1|270|280|305|o|0|238320||12938:1,12811:1,15408:12|Crusader's Tanning Rack
1224621|Scarlet Infiltrator's Trousers|238278|1|270|280|305|o|0|238312||12938:1,12811:1,8170:12|Crusader's Tanning Rack
16661|Storm Gauntlets|12632|1|270|290|310|v|40000|12703|Magnus Frostwake@1422@A;Magnus Frostwake@1422@H|8170:20,12810:4,7080:4,12361:4,14341:1|
19090|Stormshroud Shoulders|15058|1|270|290|310|o|0|15764||8170:12,7080:3,7082:3,12810:2,14341:1|
1254974|Supple Scorpid Vest|252599|1|270|290|310|v|100000|252933|Pexmit@2482@A;Pexmit@2482@H|8170:20,15408:10,14341:1|
1255022|Tooled Leather Bracers|252557|1|270|290|310|o|0|252885||8170:10,14341:1,6261:1|
1255023|Wicked Leather Shoulders|252556|1|270|290|310|o|0|252884||8170:12,14341:1,2325:1,15407:1|
1255019|Blue Suede Bracers|252559|1|275|295|315|o|0|252888||8170:10,14341:1,6260:1|
19091|Runic Leather Pants|15095|1|275|295|315|o|0|15765||8170:18,14047:12,12810:2,14341:1|
1226690|Scarlet Ammo Pouch|238926|1|275|280|290|o|0|238928||12811:1,15408:24,15407:2|
1226689|Scarlet Quiver|238925|1|275|280|290|o|0|238927||12811:1,8170:24,15407:2|
1255020|Tooled Leather Epaulets|252558|1|275|295|315|o|0|252887||8170:12,14341:1,6261:1,15407:1|
19092|Wicked Leather Belt|15088|1|275|295|315|o|0|15768||8170:14,2325:2,14341:2|
1255017|Blue Suede Hat|252482|1|280|300|320|o|0|252890||8170:16,14341:1,6260:4|Sewing Machine
1254971|Charged Scorpid Boots|252602|1|280|300|320|o|0|252936||8170:12,15408:14,14341:1,7069:2|
24655|Green Dragonscale Gauntlets|20296|1|280|275|295|t|27000|0||8170:20,15412:30,15407:1,14341:2|
19100|Heavy Scorpid Shoulders|15081|1|280|300|320|o|0|15774||8170:14,15408:14,15407:1,14341:2|
1224625|Scarlet Huntsman's Chain|238282|1|280|285|305|o|0|238316||12938:1,12811:1,15408:12|Crusader's Tanning Rack
1224623|Scarlet Huntsman's Coif|238280|1|280|285|305|o|0|238314||12938:1,12811:2,15408:12|Crusader's Tanning Rack
1224624|Scarlet Huntsman's Pauldrons|238281|1|280|285|305|o|0|238315||12811:1,15408:10|Crusader's Tanning Rack
1224615|Scarlet Infiltrator's Bandana|238272|1|280|285|305|o|0|238306||12938:1,12811:2,8170:12|Crusader's Tanning Rack
1224616|Scarlet Infiltrator's Shoulderpads|238273|1|280|285|305|o|0|238307||12811:1,8170:10|Crusader's Tanning Rack
1224617|Scarlet Infiltrator's Vest|238274|1|280|285|305|o|0|238308||12938:1,12811:1,8170:12|Crusader's Tanning Rack
1254972|Supple Scorpid Sabatons|252601|1|280|300|320|o|0|252935||8170:20,15408:10,14341:1|
1255018|Tooled Leather Pants|252560|1|280|300|320|o|0|252889||8170:18,14341:1,6261:1,15407:1|
19101|Volcanic Shoulders|15055|1|280|300|320|o|0|15775||8170:10,7078:1,7076:1,14341:2|
19098|Wicked Leather Armor|15085|1|280|300|320|o|0|15773||8170:20,15407:2,14256:6,2325:4,14341:2|
1297126|Bileblister Claws|275610|1|285|290|295|v|75000|275586||8170:12,12810:3,7082:3,14341:6|Sewing Machine
1297135|Broodwatcher's Clenchers|275619|1|285|290|295|v|75000|275595||15408:5,12810:3,7080:3,14341:6|Sewing Machine
22815|Gordok Ogre Suit|18258|1|285|285|295|t|0|0||8170:4,14048:2,18240:1,14341:1|
1297129|Hivethrasher's Claws|275613|1|285|290|295|v|75000|275589||8170:12,12810:3,7076:3,14341:6|Sewing Machine
461673|Honed Blue Dragonscale Breastplate|227875|1|285|305|325|o|0|227898||8170:28,15415:30,15407:1,14341:1|
461661|Masterwork Volcanic Breastplate|227868|1|285|305|325|o|0|227906||8170:8,7078:1,7076:1,14341:1|
19102|Runic Leather Armor|15090|1|285|305|325|o|0|15776||8170:22,12810:4,14047:16,15407:1,14341:2|
19103|Runic Leather Shoulders|15096|1|285|305|325|o|0|15777||8170:16,12810:4,14047:18,15407:1,14341:2|
1297132|Scalegut Clenchers|275616|1|285|290|295|v|75000|275592||15408:5,12810:3,7078:3,14341:6|Sewing Machine
1297127|Bileblister Girdle|275611|1|290|295|300|v|75000|275587||8170:18,12810:3,7082:3,14341:6|Sewing Machine
19107|Black Dragonscale Leggings|15052|1|290|310|330|o|0|15781||8170:40,15416:60,12810:4,15407:1,14341:2|Sewing Machine
1297136|Broodwatcher's Belt|275620|1|290|295|300|v|75000|275596||15408:7,12810:3,7080:3,14341:6|Sewing Machine
461722|Devilcore Gauntlets|227848|1|290|310|330|o|0|228119||8170:30,15417:8,14341:1,7078:8|
19097|Devilsaur Leggings|15062|1|290|310|330|o|0|15772||8170:30,15417:14,15407:1,14341:1|Sewing Machine
19104|Frostsaber Tunic|15068|1|290|310|330|o|0|15779||8170:12,15422:12,15407:1,14341:2|
22921|Girdle of Insight|18504|1|290|310|330|o|0|18514||8170:12,12804:12,15407:2,14341:4|Sewing Machine
461655|Hardened Black Dragonscale Breastplate|227851|1|290|310|330|o|0|227902||8170:40,15416:60,15407:1,14341:2|
16728|Helm of the Great Chief|12636|1|290|290|310|o|0|12716||8170:40,12810:4,8168:60,12799:6,12364:2,14341:1|
1297130|Hivethrasher's Girdle|275614|1|290|295|300|v|75000|275590||8170:18,12810:3,7076:3,14341:6|Sewing Machine
19095|Living Breastplate|15059|1|290|310|330|o|0|15771||8170:16,12803:8,14342:2,15407:1,14341:2|Sewing Machine
22922|Mongoose Boots|18506|1|290|310|330|o|0|18515||8170:12,7082:6,11754:4,15407:2,14341:4|Sewing Machine
19054|Red Dragonscale Breastplate|15047|1|290|310|330|o|0|15730||8170:40,15414:30,14341:1|Sewing Machine
1297133|Scalegut Belt|275617|1|290|295|300|v|75000|275593||15408:7,12810:3,7078:3,14341:6|Sewing Machine
26279|Stormshroud Gloves|21278|1|290|310|330|o|0|21548||12810:6,7080:4,7082:4,15407:2,14227:2|Sewing Machine
22923|Swift Flight Bracers|18508|1|290|310|330|o|0|18516||8170:12,18512:8,15420:60,15407:4,14341:4|Sewing Machine
1297128|Bileblister Boots|275612|1|295|295|300|v|75000|275588||8170:15,12810:3,7082:3,14341:6|Sewing Machine
1297137|Broodwatcher's Treaders|275621|1|295|295|300|v|75000|275597||15408:6,12810:3,7080:3,14341:6|Sewing Machine
20853|Corehound Boots|16982|1|295|315|335|v|150000|17022||17012:20,17010:6,17011:2,14341:2|
1297131|Hivethrasher's Boots|275615|1|295|295|300|v|75000|275591||8170:15,12810:3,7076:3,14341:6|Sewing Machine
461645|Honed Blue Dragonscale Shoulders|227873|1|295|315|335|o|0|227899||8170:28,15415:30,12810:2,15407:1,14341:1|
16746|Invulnerable Mail|12641|1|295|295|310|o|0|12728||249427:20,12810:30,12364:6,12800:6,249429:10,14341:2|
1297134|Scalegut Treaders|275618|1|295|295|300|v|75000|275594||15408:6,12810:3,7078:3,14341:6|Sewing Machine
23704|Timbermaw Brawlers|19049|1|295|315|335|v|40000|19327|Meilosh@1448@A;Meilosh@1448@H|12810:8,12804:6,12803:6,15407:2,14227:2|Sewing Machine
20855|Black Dragonscale Boots|16984|1|300|320|340|v|160000|17025||12810:6,15416:30,17010:4,17011:3,14341:2|
1254968|Black Dragonscale Helm|252605|1|300|320|340|o|0|252939||8170:20,15416:40,12810:12,15407:4,249429:10,14341:2,248825:20|Sewing Machine
24124|Blood Tiger Breastplate|19688|1|300|320|340|v|50000|19772|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|19768:35,19726:2,15407:3,14341:3|
24125|Blood Tiger Shoulders|19689|1|300|320|340|v|50000|19773|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|19768:25,19726:2,15407:3,14341:3|
1254969|Blue Dragonscale Helm|252604|1|300|320|340|o|0|252938||8170:20,15415:40,12810:12,15407:6,249429:10,14341:2,248825:20|Sewing Machine
24654|Blue Dragonscale Leggings|20295|1|300|310|330|t|45000|0||8170:28,15415:36,15407:2,14341:2|Sewing Machine
28474|Bramblewood Belt|22761|1|300|320|340|o|0|22769||12810:4,12803:2,15407:1|
28473|Bramblewood Boots|22760|1|300|320|340|o|0|22770||12810:6,18512:2,12803:2,15407:2|
28472|Bramblewood Helm|22759|1|300|320|340|o|0|22771||12810:12,19726:2,12803:2,15407:2|
461653|Brilliant Chromatic Cloak|227869|1|300|320|340|o|0|227910||8170:30,12607:12,15416:30,15414:30,15407:5,14341:8|
22926|Chromatic Cloak|18509|1|300|320|340|o|0|18517||8170:30,12607:12,15416:30,15414:30,15407:5,14341:8|Sewing Machine
23708|Chromatic Gauntlets|19157|1|300|320|340|v|90000|19331||17010:5,17011:2,17012:4,12607:4,15407:4,14227:4|
22727|Core Armor Kit|18251|1|300|320|340|o|0|18252||17012:3,14341:2|
23709|Corehound Belt|19162|1|300|320|340|v|90000|19332||17010:8,17012:12,12810:10,15407:4,14227:4|
1255015|Dawn Armor|252483|1|300|320|340|o|0|252892||12810:6,12809:10,7080:20,249429:10,15407:4,14341:10,248825:20|Sewing Machine
461724|Devilcore Leggings|227847|1|300|320|340|o|0|228120||8170:30,15417:20,15407:1,14341:1,7078:10|
24703|Dreamscale Breastplate|20380|1|300|320|340|t|0|20382||12810:12,20381:6,12803:4,15407:4,14227:6|Sewing Machine
1306528|Elderwild Pants|279254|1|300|310|325|o|0|279303||274030:3,248824:2,248825:18|Sewing Machine
1306526|Elderwild Waistcord|279252|1|300|310|325|o|0|279301||274030:2,248824:1,248825:12|Sewing Machine
1306529|Eternity Pauldrons|279255|1|300|310|325|o|0|279304||274030:2,248824:1,248825:12|Sewing Machine
461754|Girdle of Arcane Insight|227882|1|300|320|340|o|0|228319||8170:12,12804:12,15407:2,14341:4|
23706|Golden Mantle of the Dawn|19058|1|300|315|335|v|40000|19329|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|12810:8,12803:4,12809:4,15407:2,14341:2|Sewing Machine
1292968|Grimstitch Boots|273931|1|300|320|330|o|0|273999||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292966|Grimstitch Gloves|273929|1|300|320|330|o|0|273997||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292965|Grimstitch Pants|273928|1|300|320|330|o|0|273996||274030:5,15407:4,248825:24,14341:8|Sewing Machine
1292967|Grimstitch Spaulders|273930|1|300|320|330|o|0|273998||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292932|Grovekeeper Boots|273895|1|300|320|330|o|0|273963||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292934|Grovekeeper Gauntlets|273897|1|300|320|330|o|0|273965||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292921|Grovekeeper Grips|273885|1|300|320|330|o|0|273953||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292930|Grovekeeper Handguards|273893|1|300|320|330|o|0|273961||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292925|Grovekeeper Kilt|273888|1|300|320|330|o|0|273956||274030:5,15407:4,248825:24,14341:8|Sewing Machine
1292933|Grovekeeper Leggings|273896|1|300|320|330|o|0|273964||274030:5,15407:4,248825:24,14341:8|Sewing Machine
1292929|Grovekeeper Legguards|273892|1|300|320|330|o|0|273960||274030:5,15407:4,248825:24,14341:8|Sewing Machine
1292927|Grovekeeper Mantle|273890|1|300|320|330|o|0|273958||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292926|Grovekeeper Mitts|273889|1|300|320|330|o|0|273957||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292931|Grovekeeper Pauldrons|273894|1|300|320|330|o|0|273962||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292928|Grovekeeper Sandals|273891|1|300|320|330|o|0|273959||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292923|Grovekeeper Shoulderpads|273886|1|300|320|330|o|0|273954||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292935|Grovekeeper Spaulders|273898|1|300|320|330|o|0|273966||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292924|Grovekeeper Stompers|273887|1|300|320|330|o|0|273955||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292936|Grovekeeper Treads|273899|1|300|320|330|o|0|273967||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292920|Grovekeeper Trousers|273884|1|300|320|330|o|0|273952||274030:5,15407:4,248825:24,14341:8|Sewing Machine
461657|Hardened Black Dragonscale Leggings|227852|1|300|320|340|o|0|227903||8170:40,15416:60,12810:4,15407:1,14341:2|
461659|Hardened Black Dragonscale Shoulders|227853|1|300|320|340|o|0|227904||8170:44,15416:45,12810:2,15407:1,14341:1|
23629|Heavy Timbermaw Boots|19048|1|300|300|320|v|40000|19204|Meilosh@1448@A;Meilosh@1448@H|8170:20,7076:6,12803:6,14341:1|Sewing Machine
22927|Hide of the Wild|18510|1|300|320|340|o|0|18518||8170:30,12803:12,7080:10,18512:8,15407:3,14341:8|Sewing Machine
28224|Icy Scale Bracers|22665|1|300|320|340|t|0|22698||22682:4,15408:16,7080:2,15407:2,14227:4|
28222|Icy Scale Breastplate|22664|1|300|320|340|t|0|22696||22682:7,15408:24,7080:2,15407:4,14227:4|
28223|Icy Scale Gauntlets|22666|1|300|320|340|t|0|22697||22682:5,15408:16,7080:2,15407:3,14227:4|
1255012|Ironfeather Leggings|252486|1|300|320|340|o|0|252895||8170:20,15420:120,1529:4,15407:2,14341:4,249429:10,248825:20|Sewing Machine
23707|Lava Belt|19149|1|300|320|340|v|60000|19330||17011:5,15407:4,14227:4|Sewing Machine
1255016|Living Crown|252561|1|300|320|340|o|0|252891||8170:20,12803:20,7080:20,249429:10,15407:4,14341:10,248825:20|Sewing Machine
461690|Mastercrafted Shifting Cloak|227854|1|300|320|340|o|0|228276||8170:30,7082:12,12753:4,12809:8,15407:4,14341:8|
461663|Masterwork Volcanic Shoulders|227866|1|300|320|340|o|0|227907||8170:10,7078:1,7076:1,14341:2|
23710|Molten Belt|19163|1|300|320|340|v|90000|19333||17010:2,17011:7,7076:6,15407:4,14227:4|
20854|Molten Helm|16983|1|300|320|340|v|160000|17023||17012:15,17010:3,17011:6,14341:2|
1306531|Mourning Handguards|279257|1|300|310|325|o|0|279306||274030:2,248824:1,248825:12|Sewing Machine
19093|Onyxia Scale Cloak|15138|1|300|320|340|o|0|15769||15410:1,14044:1,14341:1|Sewing Machine
1306527|Outlaw's Collar|279253|1|300|310|325|o|0|279302||274030:3,248824:2,248825:22|Sewing Machine
28221|Polar Bracers|22663|1|300|320|340|t|0|22695||22682:4,12810:12,7080:2,15407:2,14227:4|
28220|Polar Gloves|22662|1|300|320|340|t|0|22694||22682:5,12810:12,7080:2,15407:3,14227:4|
28219|Polar Tunic|22661|1|300|320|340|t|0|22692||22682:7,12810:16,7080:2,15407:4,14227:4|
24123|Primal Batskin Bracers|19687|1|300|320|340|v|50000|19771|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|19767:8,15407:3,12803:4,14341:3|
24122|Primal Batskin Gloves|19686|1|300|320|340|v|50000|19770|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|19767:10,15407:4,12803:4,14341:3|
24121|Primal Batskin Jerkin|19685|1|300|320|340|v|50000|19769|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|19767:14,15407:5,12803:4,14341:4|
1254967|Pristine Scorpid Leggings|252606|1|300|320|340|o|0|252940||8170:20,15408:40,12810:12,15407:4,249429:10,14341:2,248825:20|Sewing Machine
1254970|Red Dragonscale Leggings|252603|1|300|320|340|o|0|252937||8170:20,15414:40,12810:12,15407:4,249429:10,14341:2,248825:20|Sewing Machine
24849|Sandstalker Bracers|20476|1|300|310|330|t|0|20509||20501:1,20498:20,18512:2|Sewing Machine
24851|Sandstalker Breastplate|20478|1|300|310|330|t|0|20511||20501:3,20498:40,18512:2,15407:2|Sewing Machine
24850|Sandstalker Gauntlets|20477|1|300|310|330|t|0|20510||20501:2,20498:30,18512:2,15407:1|Sewing Machine
1263079|Sewing Machine|279945|1|300|300|300|o|0|273121||273130:1,8170:5,14341:1|
22928|Shifting Cloak|18511|1|300|320|340|o|0|18519||8170:30,7082:12,12753:4,12809:8,15407:4,14341:8|Sewing Machine
1299917|Spiritcaller Boots|276541|1|300|320|330|o|0|276545||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292975|Spiritcaller Epaulets|273938|1|300|320|330|o|0|274006||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292974|Spiritcaller Gauntlets|273937|1|300|320|330|o|0|274005||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1299915|Spiritcaller Gloves|276539|1|300|320|330|o|0|276543||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292976|Spiritcaller Greaves|273939|1|300|320|330|o|0|274007||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292970|Spiritcaller Grips|273933|1|300|320|330|o|0|274001||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1299914|Spiritcaller Kilt|276538|1|300|320|330|o|0|276542||274030:5,15407:4,248825:24,14341:8|Sewing Machine
1292969|Spiritcaller Leggings|273932|1|300|320|330|o|0|274000||274030:5,15407:4,248825:24,14341:8|Sewing Machine
1299916|Spiritcaller Mantle|276540|1|300|320|330|o|0|276544||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292973|Spiritcaller Pants|273936|1|300|320|330|o|0|274004||274030:5,15407:4,248825:24,14341:8|Sewing Machine
1292971|Spiritcaller Spaulders|273934|1|300|320|330|o|0|274002||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292972|Spiritcaller Treads|273935|1|300|320|330|o|0|274003||274030:3,15407:2,248825:18,14341:8|Sewing Machine
24846|Spitfire Bracers|20481|1|300|310|330|t|0|20506||20500:1,20498:20,7078:2|Sewing Machine
24848|Spitfire Breastplate|20479|1|300|310|330|t|0|20508||20500:3,20498:40,7078:2,15407:2|Sewing Machine
24847|Spitfire Gauntlets|20480|1|300|305|325|t|0|20507||20500:2,20498:30,7078:2,15407:1|Sewing Machine
461706|Swift Flight Vambraces|227883|1|300|320|340|o|0|228301||8170:12,18512:8,15420:60,15407:4,14341:4|
1255014|Timbermaw Tunic|252484|1|300|320|340|o|0|252893||12810:6,12804:20,12803:20,249429:10,15407:4,14341:10,248825:20|Sewing Machine
1306530|Tranquil Wristguards|279256|1|300|310|325|o|0|279305||274030:1,248824:1,248825:10|Sewing Machine
1255013|Warbear Helm|252485|1|300|320|340|o|0|252894||8170:20,15419:20,14341:4,15407:2,249429:10,248825:20|Sewing Machine
1306532|Wild Leather Armor Kit|279258|1|300|310|325|o|0|279307||248825:22,14341:3|Sewing Machine
1292938|Wildstalker's Gauntlets|273901|1|300|320|330|o|0|273969||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292940|Wildstalker's Greaves|273903|1|300|320|330|o|0|273971||274030:3,15407:2,248825:18,14341:8|Sewing Machine
1292937|Wildstalker's Legguards|273900|1|300|320|330|o|0|273968||274030:5,15407:4,248825:24,14341:8|Sewing Machine
1292939|Wildstalker's Spaulders|273902|1|300|320|330|o|0|273970||274030:3,15407:2,248825:18,14341:8|Sewing Machine
]==]
R[171] = [==[
11447|Draught of Water Walking|8827|1||190|230|o|0|0||6370:1,3357:1,3372:1|
1213544|Flask of Unyielding Sorrow|233966|1||315|330|o|0|0||16203:1,234012:1,13511:1,8925:1|Philosopher's Stone, Alchemy Lab
22430|Refined Scale of Onyxia|17967|1||315|330|o|0|0||15410:1|Philosopher's Stone
7183|Elixir of Minor Defense|5997|1|1|55|95|a|0|0||765:1,2447:1,3371:1|
1245250|Elixir of Minor Force|247755|1|1|10|15|a|0|0||765:1,3371:1|
1245246|Minor Arcane Elixir|247754|1|1|10|15|a|0|0||2447:1,3371:1|
1250793|Elixir of Minor Spirit|250344|1|15|20|25|o|0|250380||2449:2,2447:1,3371:1|
2329|Elixir of Minor Strength|2454|1|15|55|95|t|50|0||2449:1,765:1,3371:1|
3170|Minor Troll's Blood Elixir|3382|1|15|60|100|t|50|0||2447:1,2449:2,3371:1|
1230564|Mana Well|279956|1|20|20|20|t|100|0||2447:1,3371:1|
1250788|Minor Mageblood Elixir|250339|1|25|30|35|o|0|250375||785:2,3371:1|
2331|Minor Mana Potion|2455|1|25|65|105|t|100|0||785:1,2447:1,3371:1|
1251741|Minor Mender's Potion|250944|1|30|35|40|o|0|250988||785:2,2453:1,3371:1|
1251729|Minor Spellblasting Potion|250932|1|35|40|45|o|0|250976||765:1,2447:1,3371:1|
1249630|Cerulean Dye|249409|1|40|50|90|t|150|0||249399:2,3371:1|
1251735|Minor Frenzy Potion|250938|1|40|45|50|o|0|250982||2449:1,765:1,3371:1|
2332|Minor Rejuvenation Potion|2456|1|40|70|110|t|150|0||785:2,2447:1,3371:1|
1249633|Sulfuric Acid|249410|1|40|50|90|t|150|0||249391:2,3371:1|
1250779|Minor Cleric's Elixir|250330|1|45|50|55|o|0|250366||785:2,2453:1,3371:1|
3230|Elixir of Minor Agility|2457|1|50|80|120|o|0|2553||2452:1,765:1,3371:1|
2334|Elixir of Minor Fortitude|2458|1|50|80|120|t|250|2554||2449:2,2447:1,3371:1|
4508|Minor Discolored Healing Potion|4596|1|50|55|95|t|10|4597||3371:1,2447:1,730:1|
6617|Rage Potion|5631|1|60|90|130|v|100|5640|Defias Profiteer@1436@A;Defias Profiteer@1436@H|5635:1,2450:1,3371:1|
2335|Swiftness Potion|2459|1|60|90|130|o|0|2555||2452:1,2450:1,3371:1|
1250794|Elixir of Lesser Spirit|250345|1|65|70|75|v|1625|250381|Apothecary Durelle@1413@H;Nina Surefire@1433@A|3355:2,785:1,3371:1|
1250789|Lesser Mageblood Elixir|250340|1|75|80|85|v|1875|250376|Apothecary Durelle@1413@H;Nina Surefire@1433@A|3356:3,3371:1|
7836|Blackmouth Oil|6370|1|80|80|100|t|250|0||6358:2,3371:1|
1251742|Lesser Mender's Potion|250945|1|80|85|90|o|0|250989||3356:2,3357:2,3372:1|
1244645|Lesser Discolored Healing Potion|247239|1|85|85|125|t|100|0||3371:1,2450:1,730:1|
1251730|Lesser Spellblasting Potion|250933|1|85|90|95|o|0|250977||785:1,765:2,3371:1|
7179|Draught of Water Breathing|5996|1|90|120|160|t|450|0||3820:1,6370:2,3371:1|
426607|Elixir of Coalesced Regret|210708|1|90|90|110|o|0|210709||3820:5,3372:1,3369:5,11083:1|
8240|Elixir of Giant Growth|6662|1|90|120|160|o|0|6663||6522:1,2449:1,3371:1|
3171|Elixir of Wisdom|3383|1|90|120|160|t|500|0||785:1,2450:2,3371:1|
1251736|Lesser Frenzy Potion|250939|1|90|95|100|o|0|250983||2450:1,2449:2,3371:1|
1250801|Elixir of Lesser Intellect|250353|1|95|100|105|v|2375|250388|Apothecary Durelle@1413@H;Nina Surefire@1433@A|3356:3,3372:1|
1250780|Lesser Cleric's Elixir|250331|1|95|100|105|v|2375|250367|Apothecary Durelle@1413@H;Nina Surefire@1433@A|3356:2,3357:2,3372:1|
2365|Draught of Tongues|2460|1|100|100|140|o|0|2556||2449:2,785:2,3371:1|
7255|Holy Protection Potion|6051|1|100|130|170|v|800|6053|Xandar Goodbeard@1432@A;Kzixx@1431@H|2453:1,2452:1,3371:1|
7841|Swim Speed Potion|6372|1|100|130|170|t|1000|0||2452:1,6370:1,3371:1|
3172|Minor Magic Resistance Potion|3384|1|110|135|175|o|0|3393||785:3,3355:1,3371:1|
1250795|Elixir of Spirit|250346|1|115|120|125|o|0|250382||3358:3,3356:1,3372:1|
1250791|Lesser Arcane Elixir|250342|1|120|125|130|v|3000|250378|Apothecary Durelle@1413@H;Nina Surefire@1433@A|3356:4,3372:1|
3173|Lesser Mana Potion|3385|1|120|145|185|t|1500|0||785:1,3820:1,3371:1|
1249631|Magenta Dye|249430|1|120|130|155|t|1500|0||249424:2,3372:1|
3174|Potion of Poison Cleansing|3386|1|120|145|185|o|0|3394||1288:1,2453:1,3372:1|
3176|Lesser Troll's Blood Elixir|3388|1|125|150|190|t|1500|0||2453:2,2450:2,3372:1|
3177|Elixir of Lesser Defense|3389|1|130|155|195|t|2000|0||3355:1,3820:1,3372:1|
7837|Fire Oil|6371|2|130|150|170|t|1000|0||6359:2,3371:1|
1251743|Mender's Potion|250946|1|130|135|140|v|3250|250990|Apothecary Durelle@1413@H;Nina Surefire@1433@A|3819:2,4625:2,3372:1|
1244646|Discolored Healing Potion|247240|1|135|135|175|t|500|0||3372:1,2453:1,730:1|
1250802|Elixir of Intellect|250354|1|135|140|145|o|0|250389||3358:3,3372:1|
7256|Shadow Protection Potion|6048|1|135|160|200|v|900|6054|Christoph Jeffcoat@1416@H;Harklan Moongrove@1440@A|3369:1,3356:1,3372:1|
1251731|Spellblasting Potion|250934|1|135|140|145|v|3375|250978|Apothecary Durelle@1413@H;Nina Surefire@1433@A|3355:1,3369:1,3371:1|
7845|Elixir of Fire Power|6373|1|140|165|205|t|3000|0||6371:2,3356:1,3372:1|
2333|Elixir of Lesser Agility|3390|1|140|165|205|o|0|3396||3355:1,2452:1,3372:1|
1263005|Fermenter|279970|1|140|140|140|o|0|273085||3372:1,3356:1,2452:1|
1251737|Frenzy Potion|250940|1|140|145|150|v|3500|250984|Apothecary Durelle@1413@H;Nina Surefire@1433@A|3818:2,2450:2,3372:1|
1250781|Cleric's Elixir|250332|1|145|150|155|o|0|250368||3819:2,4625:2,3372:1|
1250783|Elixir of Fortitude|250334|1|150|155|160|o|0|250370||3821:4,3372:1|
3188|Elixir of Ogre Strength|3391|1|150|175|215|o|0|6211||2449:1,3356:1,3372:1|
1250798|Elixir of Strength|250349|1|150|155|160|o|0|250385||3355:3,3821:1,3372:1|
6624|Free Action Potion|5634|1|150|175|215|v|1800|5642|Kor'geld@1454@H;Ulthir@1457@A|6370:2,3820:1,3372:1|
3452|Mana Potion|3827|1|160|180|220|t|5000|0||3820:1,3356:1,3372:1|
1250796|Elixir of Greater Spirit|250347|1|165|170|175|v|4125|250383|Apothecary Durelle@1413@H;Nina Surefire@1433@A|8836:3,8831:2,8925:1|
7257|Fire Protection Potion|6049|1|165|210|250|v|1500|6055|Nandar Branson@1424@A;Jeeda@1442@H|4402:1,6371:1,3372:1|
3448|Lesser Invisibility Potion|3823|1|165|185|225|t|5000|0||3818:1,3355:1,3372:1|
3449|Shadow Oil|3824|2|165|190|230|v|1500|6068|Bliztik@1431@A;Bliztik@1431@H|3818:4,3369:4,3372:1|Fermenter
3450|Elixir of Lesser Fortitude|3825|1|175|195|235|t|6000|3830||3355:1,3821:1,3372:1|
6618|Great Rage Potion|5633|1|175|195|235|v|2000|5643|Hagrus@1454@H;Ulthir@1457@A|5637:1,3356:1,3372:1|
1244647|Greater Discolored Healing Potion|247241|1|175|175|215|t|1500|0||3372:1,3356:1,730:1|
1250790|Greater Mageblood Elixir|250341|1|175|180|185|v|4375|250377|Apothecary Durelle@1413@H;Nina Surefire@1433@A|8839:3,8836:2,8925:1|
1251744|Greater Mender's Potion|250947|1|180|185|190|o|0|250991||8836:2,8831:1,8925:1|
3451|Troll's Blood Elixir|3826|1|180|200|240|o|0|3831||3357:1,2453:1,3372:1|
11449|Elixir of Agility|8949|1|185|205|245|t|6500|0||3820:1,3821:1,3372:1|
1251732|Greater Spellblasting Potion|250935|1|185|190|195|o|0|250979||3356:2,3818:1,3372:1|
21923|Elixir of Frost Power|17708|1|190|210|250|o|0|17709||3819:2,3358:1,3372:1|
7258|Frost Protection Potion|6050|1|190|205|245|v|2000|6056|Drovnar Strongbrew@1417@A;Glyx Brewright@1434@H|3819:1,3821:1,3372:1|
1251738|Greater Frenzy Potion|250941|1|190|195|200|o|0|250985||4625:3,3818:2,3372:1|
439960|Lesser Arcane Elixir|217398|1|190|210|215|o|0|217399||3356:1,3821:1,8925:1|
7259|Nature Protection Potion|6052|1|190|210|250|v|2000|6057|Glyx Brewright@1434@A;Glyx Brewright@1434@H|3357:1,3820:1,3372:1|
3453|Draught of Detect Lesser Invisibility|3828|1|195|215|255|o|0|3832||3358:1,3818:1,3372:1|
11450|Elixir of Defense|8951|1|195|215|255|t|7500|0||3355:1,3821:1,3372:1|
1250782|Greater Cleric's Elixir|250333|1|195|200|205|v|4875|250369|Apothecary Durelle@1413@H;Nina Surefire@1433@A|8836:3,8831:1,8925:1|
1250776|Potion of Predatory Senses|250327|1|195|200|205|o|0|250363||3818:2,3821:2,3372:1|
12609|Catseye Draught|10592|1|200|220|260|t|8000|0||3821:1,3818:1,3372:1|
1250784|Elixir of Greater Fortitude|250335|1|200|205|210|v|5000|250371|Apothecary Durelle@1413@H;Nina Surefire@1433@A|8838:4,8925:1|
3454|Frost Oil|3829|2|200|220|260|v|2500|14634|Bro'kin@1416@A;Bro'kin@1416@H|3358:4,3819:2,3372:1|Fermenter
435969|Insulating Gniodine|213372|1|200|200|220|o|0|215433||3372:1,213371:5|
11448|Greater Mana Potion|6149|1|205|220|260|t|9000|0||3358:1,3821:1,3372:1|
11451|Oil of Immolation|8956|1|205|220|260|t|8000|0||4625:1,3821:1,8925:1|
1250775|Revealing Draught|250326|1|205|205|210|o|0|250362||3818:3,3358:1,3372:1|
11456|Goblin Rocket Fuel|9061|2|210|225|265|o|0|10644||4625:1,9260:1,3372:1|Fermenter
11453|Magic Resistance Potion|9036|1|210|225|265|o|0|9293||3358:1,8831:1,8925:1|
22808|Draught of Greater Water Breathing|18294|1|215|230|270|t|10000|0||7972:1,8831:2,8925:1|
4942|Lesser Stoneshield Potion|4623|1|215|230|270|o|0|4624||3858:1,3821:1,3372:1|
11452|Restorative Potion|9030|1|215|225|265|t|0|0||7067:1,3821:1,8925:1|
1249632|Viridian Dye|249431|1|215|230|270|t|10000|0||249274:2,8925:1|Fermenter
435971|Mildly Irradiated Rejuvenation Potion|215162|5|225|225|235|o|0|215163||213371:1,2456:1,215430:3,8925:5|
11459|Philosopher's Stone|9149|1|225|240|280|v|8000|9303|Alchemist Pestlezugg@1446@A;Alchemist Pestlezugg@1446@H|3575:4,9262:1,8831:4,4625:4|
11479|Transmute: Iron to Gold|3577|1|225|240|280|t|2500|9304||3575:1|Philosopher's Stone
11480|Transmute: Mithril to Truesilver|6037|1|225|240|280|t|10000|9305||3860:1|Philosopher's Stone
11458|Wildvine Potion|9144|1|225|225|250|o|0|9294||8153:1,8831:1,8925:1|
11460|Draught of Detect Undead|9154|1|230|245|285|t|5000|0||8836:1,8925:1|
15833|Dreamless Sleep Potion|12190|1|230|245|285|t|10000|0||8831:3,8925:1|
1244648|Superior Discolored Healing Potion|247242|1|230|230|270|t|5000|0||8925:1,8838:1,730:1|
1251745|Superior Mender's Potion|250948|1|230|235|240|o|0|250992||8838:2,8836:1,8925:1|
11461|Arcane Elixir|9155|1|235|250|290|t|10000|0||8839:1,3821:1,8925:1|
11465|Elixir of Greater Intellect|9179|1|235|250|290|t|12000|0||8839:1,3358:1,8925:1|
11464|Invisibility Potion|9172|1|235|250|290|o|0|9295||8845:1,8838:1,8925:1|
1251733|Superior Spellblasting Potion|250936|1|235|240|245|o|0|250980||3819:2,3358:2,3372:1|
11468|Draught of Dream Vision|9197|1|240|255|295|o|0|9297||8831:3,8925:1|
11467|Elixir of Greater Agility|9187|1|240|255|295|t|12000|0||8838:1,3821:1,8925:1|
11466|Gift of Arthas|9088|1|240|255|295|o|0|9296||8836:1,8839:1,8925:1|
1251739|Superior Frenzy Potion|250942|1|240|245|250|o|0|250986||8839:3,4625:2,8925:1|
1251751|Dragonfire Potion|250953|1|245|250|255|v|6125|250997|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13465:2,4625:2,8925:1|
11472|Elixir of Greater Strength|9206|1|245|260|300|o|0|9298||8838:1,8846:1,8925:1|
11473|Ghost Dye|9210|2|245|260|300|v|9000|9302|Logannas@1444@A;Bronk@1444@H|8845:2,4342:1,8925:1|Fermenter
1244421|Distilled Firewater|246948|1|250|260|270|o|0|236754||3819:4,8846:2,3372:1|
11478|Draught of Detect Demon|9233|1|250|265|305|t|14000|0||8846:2,8925:1|
26277|Elixir of Holy Power|21546|1|250|265|305|o|0|21547||6371:3,4625:3,8925:1|
11476|Elixir of Shadow Power|9264|1|250|265|305|v|10000|9301|Maria Lumere@1453@A;Algernon@1458@H|8845:3,8925:1|
1250778|Elixir of the Phalanx|250329|1|250|255|260|v|6250|250365|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13464:2,8838:4,8925:1|
3175|Limited Invulnerability Potion|3387|1|250|275|315|o|0|3395||8839:2,8845:1,8925:1|
1231583|Major Discolored Healing Potion|241650|1|250|290|330|t|10000|241651||8925:1,13466:1,730:1|
11477|Potion of Demon Slaying|9224|1|250|265|305|v|10000|9300|Rartar@1435@H;Nina Lightbrew@1419@A|8846:1,8845:1,8925:1|
17551|Stonescale Oil|13423|2|250|250|260|t|15000|0||13422:1,3372:1|
17552|Mighty Rage Potion|13442|1|255|270|310|o|0|13476||8846:3,8925:1|
17553|Superior Mana Potion|13443|1|260|275|315|v|12000|13477|Ulthir@1457@A;Algernon@1458@H|8838:2,8839:2,8925:1|
1251749|Caustic Smog Potion|250951|1|265|270|275|v|6625|250995|Apothecary Durelle@1413@H;Nina Surefire@1433@A|8845:2,3369:2,8925:1|
17554|Elixir of Greater Defense|13445|1|265|280|320|v|13000|13478|Kor'geld@1454@H;Soolie Berryfizz@1455@A|13423:2,8838:1,8925:1|
17555|Elixir of the Sages|13447|1|270|285|325|o|0|13479||13463:1,13466:2,8925:1|
17557|Elixir of Brute Force|13453|1|275|290|330|o|0|13481||8846:2,13466:2,8925:1|
1250777|Elixir of Cunning|250328|1|275|280|285|v|6875|250364|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13463:3,8846:2,8925:1|
1250799|Elixir of Ferocity|250350|1|275|280|285|v|6875|250386|Apothecary Durelle@1413@H;Nina Surefire@1433@A|8846:3,8845:1,8925:1|
1250787|Elixir of Sages|250338|1|275|280|285|v|6875|250374|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13463:4,13464:2,18256:1|
1250797|Elixir of the Whale|250348|1|275|280|285|v|6875|250384|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13463:3,8846:1,8925:1|
24366|Greater Dreamless Sleep Potion|20002|1|275|290|330|v|50000|20012|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|13463:2,13464:1,8925:1|
24365|Mageblood Elixir|20007|1|275|290|330|v|50000|20011|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|13463:1,13466:2,8925:1|
1251748|Potion of Venomous Blood|250950|1|275|280|285|v|6875|250994|Apothecary Durelle@1413@H;Nina Surefire@1433@A|8846:3,13466:2,8925:1|
17559|Transmute: Air to Fire|7078|1|275|275|290|v|15000|13482|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|7082:1|Philosopher's Stone
17187|Transmute: Arcanite|12360|1|275|275|290|v|50000|12958|Alchemist Pestlezugg@1446@A;Alchemist Pestlezugg@1446@H|12359:1,12363:1|Philosopher's Stone
17566|Transmute: Earth to Life|12803|1|275|275|290|o|0|13489||7076:1|Philosopher's Stone
17561|Transmute: Earth to Water|7080|1|275|275|290|v|15000|13484|Meilosh@1448@A;Meilosh@1448@H|7076:1|Philosopher's Stone
17560|Transmute: Fire to Earth|7076|1|275|275|290|v|15000|13483||7078:1|Philosopher's Stone
1317279|Transmute: Legionite|251290|1|275|275|290|o|0|284871||251291:1,248819:1|Philosopher's Stone
17565|Transmute: Life to Earth|7076|1|275|275|290|o|0|13488||12803:1|Philosopher's Stone
17563|Transmute: Undeath to Water|7080|1|275|275|290|o|0|13486||12808:1|Philosopher's Stone
17562|Transmute: Water to Air|7082|1|275|275|290|v|15000|13485|Magnus Frostwake@1422@A;Magnus Frostwake@1422@H|7080:1|Philosopher's Stone
17564|Transmute: Water to Undeath|12808|1|275|275|290|o|0|13487||7080:1|Philosopher's Stone
17571|Elixir of the Mongoose|13452|1|280|295|335|o|0|13491||13465:2,13466:2,8925:1|
1250786|Elixir of the Owl|250337|1|280|285|290|v|7000|250373|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13463:4,13465:2,18256:1|
17570|Greater Stoneshield Potion|13455|1|280|295|335|o|0|13490||13423:3,10620:1,8925:1|
1251747|Major Mender's Potion|250949|1|280|285|290|v|7000|250993|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13463:3,8838:1,18256:1|
1251753|Potion of Beast Slaying|250955|1|280|285|290|v|10000|250999|Algernon@1458@H|8846:2,13466:2,18256:1|
1251752|Potion of Elemental Purging|250954|1|280|285|290|v|7000|250998|Apothecary Durelle@1413@H;Nina Surefire@1433@A|4625:2,3819:2,8925:1|
1250792|Elixir of Nature Power|250343|1|285|290|295|v|7125|250379|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13464:4,8838:2,8925:1|
1250785|Elixir of Wicked Regeneration|250336|1|285|290|295|v|7125|250372|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13464:3,13463:2,8925:1|
17573|Greater Arcane Elixir|13454|1|285|300|340|o|0|13493||13463:3,13465:1,8925:1|
24367|Living Action Potion|20008|1|285|300|340|v|50000|20013|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|13467:2,13465:2,10286:2,8925:1|
1251734|Major Spellblasting Potion|250937|1|285|290|295|v|7125|250981|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13463:2,13465:1,18256:1|
17572|Purification Potion|13462|1|285|300|340|o|0|13492||13467:2,13466:2,8925:1|
17577|Greater Arcane Protection Potion|13461|1|290|305|345|o|0|13497||11176:1,13463:1,8925:1|
17574|Greater Fire Protection Potion|13457|1|290|305|345|o|0|13494||7068:1,13463:1,8925:1|
17575|Greater Frost Protection Potion|13456|1|290|305|345|o|0|13495||7070:1,13463:1,8925:1|
17579|Greater Holy Protection Potion|13460|1|290|305|345|o|0|13500||7069:1,13463:1,8925:1|
17576|Greater Nature Protection Potion|13458|1|290|305|345|o|0|13496||7067:1,13463:1,8925:1|
17578|Greater Shadow Protection Potion|13459|1|290|305|345|o|0|13499||3824:1,13463:1,8925:1|
1251740|Major Frenzy Potion|250943|1|290|295|300|v|7250|250987|Apothecary Durelle@1413@H;Nina Surefire@1433@A|13466:3,8839:2,18256:1|
24368|Major Troll's Blood Elixir|20004|1|290|305|345|v|50000|20014|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|8846:1,13466:2,8925:1|
17580|Major Mana Potion|13444|1|295|310|350|v|30000|13501|Magnus Frostwake@1422@A;Magnus Frostwake@1422@H|13463:3,13467:2,8925:1|
17632|Alchemist's Stone|13503|1|300|315|330|v|40000|13517|Dala Fairmaw@2482@A;Dala Fairmaw@2482@H|7078:8,7076:8,7082:8,7080:8,12803:8,9262:2,13468:4|Alchemy Lab
1263078|Alchemy Laboratory|279990|1|300|300|300|o|0|273112||273125:1,8925:1,13463:2|
1250800|Elixir of the Grizzly|250351|1|300|305|310|v|7500|250387|Apothecary Durelle@1413@H;Nina Surefire@1433@A|8846:3,8839:1,8925:1|
17638|Flask of Chromatic Resistance|13513|1|300|315|330|v|40000|13522|Pix Xizzix@1434@A;Pix Xizzix@1434@H|13467:30,13465:10,13468:1,8925:1|Alchemy Lab
17636|Flask of Distilled Wisdom|13511|1|300|315|330|v|40000|13520|Pix Xizzix@1434@A;Pix Xizzix@1434@H|13463:30,13467:10,13468:1,8925:1|Alchemy Lab
1293559|Flask of Natural Accuracy|274273|1|300|320|330|o|0|274277||248822:1,248821:12,13464:9,18256:1|Alchemy Lab
1293560|Flask of Natural Aggression|274274|1|300|320|330|o|0|274278||248822:1,248821:18,13465:6,18256:1|Alchemy Lab
1293561|Flask of Natural Precision|274275|1|300|320|330|o|0|274279||248822:1,248823:12,13463:9,18256:1|Alchemy Lab
1293562|Flask of Natural Swiftness|274276|1|300|320|330|o|0|274280||248822:1,248823:18,13467:6,18256:1|Alchemy Lab
17634|Flask of Petrification|13506|1|300|315|330|v|40000|13518|Pix Xizzix@1434@A;Pix Xizzix@1434@H|13423:30,13465:10,13468:1,8925:1|Philosopher's Stone, Alchemy Lab
17637|Flask of Supreme Power|13512|1|300|315|330|v|40000|13521|Pix Xizzix@1434@A;Pix Xizzix@1434@H|13463:30,13465:10,13468:1,8925:1|Alchemy Lab
17635|Flask of the Titans|13510|1|300|315|330|v|40000|13519|Pix Xizzix@1434@A;Pix Xizzix@1434@H|8846:30,13423:10,13468:1,8925:1|Alchemy Lab
22732|Major Rejuvenation Potion|18253|1|300|310|330|o|0|18257||10286:1,13464:4,13463:4,18256:1|
25146|Transmute: Elemental Fire|7068|3|300|301|310|v|120000|20761||7077:1|Philosopher's Stone
24266|Gurubashi Mojo Madness|19931|3|315|315|330|t|0|0||12938:1,19943:1,12804:6,13468:1|
]==]
R[185] = [==[
7751|Brilliant Smallfish|6290|1|1|45|85|v|40|6325|Tharynn Bouden@1429@A;Sewa Mistrunner@1456@H|6291:1|Cooking Fire
2538|Charred Wolf Meat|2679|1|1|45|85|a|0|0||2672:1|Cooking Fire
15935|Crispy Bat Wing|12224|1|1|45|85|v|25|12226|Abigail Shiel@1420@H|12223:1,2678:1|Cooking Fire
21143|Gingerbread Cookie|17197|1|1|45|85|v|25|17200|Penney Copperpinch@1454@A;Penney Copperpinch@1454@H|6889:1,17194:1|Cooking Fire
8604|Herb Baked Egg|6888|1|1|45|85|a|0|6891||6889:1,2678:1|Cooking Fire
2540|Roasted Boar Meat|2681|1|1|45|85|a|0|0||769:1|Cooking Fire
7752|Slitherskin Mackerel|787|1|1|45|85|v|40|6326|Martine Tramblay@1420@H;Kriggon Talsone@1436@A|6303:1|Cooking Fire
6412|Kaldorei Spider Kabob|5472|1|10|50|90|o|0|5482||5465:1|Cooking Fire
2539|Spiced Wolf Meat|2680|1|10|50|90|t|50|0||2672:1,2678:1|Cooking Fire
1229737|Basic Campfire|279981|1|20|1|5|a|100|0||4470:1|Flint and Tinder
818|Basic Campfire|0|1|20|25|75|t|0|0||4470:1|Flint and Tinder
6413|Scorpid Surprise|5473|1|20|60|100|v|140|5483|Grimtak@1411@H|5466:1|Cooking Fire
2795|Beer Basted Boar Ribs|2888|1|25|60|100|v|240|2889|Kendor Kabonka@1453@A|2886:1,2894:1|Cooking Fire
1249957|Peace Tea|249865|1|25|30|45|o|0|249879||159:1,2447:2|Cooking Fire
1270633|Skywall Souffle|263509|1|25|30|45|o|0|263511||6889:1,2678:1|Cooking Fire
1250156|Tasty Raptor Bites|250079|1|25|35|75|o|0|250187||3685:1,2678:4|Cooking Fire
1249963|Venomous Smoothie|249871|1|25|30|45|v|625|249885|Aza'bek@1413@H;Kalsey Sanden@1433@A|159:1,2678:1,1475:1|Cooking Fire
21144|Egg Nog|17198|1|35|75|115|v|240|17201|Penney Copperpinch@1454@A;Penney Copperpinch@1454@H|6889:1,1179:1,17196:1,17194:1|Cooking Fire
1270635|Pincer Bites|263512|1|35|40|55|o|0|263513||2675:1,2678:1|Cooking Fire
6414|Roasted Kodo Meat|5474|2|35|75|115|v|240|5484|Wunna Darkmane@1412@H|5467:1,2678:1|Cooking Fire
8607|Smoked Bear Meat|6890|1|40|80|120|v|250|6892|Drac Roughcut@1432@A;Andrew Hilbert@1421@H|3173:1|Cooking Fire
6499|Boiled Clams|5525|1|50|90|130|t|100|0||5503:1,159:1|Cooking Fire
2541|Coyote Steak|2684|1|50|90|130|t|100|0||2673:1|Cooking Fire
6415|Fillet of Frenzy|5476|2|50|90|130|v|400|5485|Laird@1439@A|5468:1,2678:1|Cooking Fire
2542|Goretusk Liver Pie|724|1|50|90|130|v|400|2697|Kendor Kabonka@1453@A|723:1,2678:1|Cooking Fire
7754|Loch Frenzy Delight|6316|1|50|90|130|v|400|6329|Khara Deepwater@1432@A|6317:1,2678:1|Cooking Fire
7753|Longjaw Mud Snapper|4592|1|50|90|130|v|400|6328|Tharynn Bouden@1429@A;Naal Mistrunner@1456@H|6289:1|Cooking Fire
7827|Rainbow Fin Albacore|5095|1|50|90|130|v|400|6368|Stuart Fleming@1437@A;Shankys@1454@H|6361:1|Cooking Fire
6416|Strider Stew|5477|2|50|90|130|v|440|5486|Tari'qa@1413@H|5469:1,4536:1|Cooking Fire
3371|Blood Sausage|3220|2|60|100|140|v|400|3679|Kendor Kabonka@1453@A|3173:1,3172:1,3174:1|Cooking Fire
9513|Thistle Tea|7676|1|60|100|140|v|200|7678|Smudge Thunderwood@1416@A;Smudge Thunderwood@1416@H|2452:1,159:1|Cooking Fire
1250157|Breakfast Omelette|250080|1|75|80|95|o|0|250188||6889:1,2678:4|Cooking Fire
2544|Crab Cake|2683|1|75|115|155|t|200|0||2674:1,2678:1|Cooking Fire
1250154|Twice-Spiced Raptor Slice|250077|1|75|115|150|o|0|250185||12184:1,2678:2|Cooking Fire
2543|Westfall Stew|733|1|75|115|155|v|200|728|Kendor Kabonka@1453@A|729:1,730:1,731:1|Cooking Fire
1270632|Critter Cookie|263507|1|80|80|85|o|0|263505||10284:5|Cooking Fire
3370|Crocolisk Steak|3662|1|80|120|160|v|400|3678|Kendor Kabonka@1453@A|2924:1,2678:1|Cooking Fire
2546|Dry Pork Ribs|2687|1|80|120|160|t|150|0||2677:1,2678:1|Cooking Fire
25704|Smoked Sagefish|21072|1|80|120|160|v|500|21099|Micha Yance@1424@A;Derak Nightfall@1416@H|21071:1,2678:1|Cooking Fire
2545|Cooked Crab Claw|2682|1|85|125|165|v|400|2698|Kendor Kabonka@1453@A|2675:1,2678:1|Cooking Fire
8238|Savory Deviate Delight|6657|1|85|125|165|o|0|6661||6522:1,2678:1|Cooking Fire
1252566|Savory Whimsyfin Delight|251525|1|85|125|165|o|0|251526||251524:1,2678:1|Cooking Fire
6501|Clam Chowder|5526|1|90|130|170|v|800|5528|Kriggon Talsone@1436@A|5503:1,1179:1,2678:1|Cooking Fire
6417|Dig Rat Stew|5478|2|90|130|170|o|0|5487||5051:1|Cooking Fire
1283400|Journeyman Campfire|279961|1|90|95|95|o|0|273087||11291:1|Flint and Tinder
3372|Murloc Fin Soup|3663|1|90|130|170|v|1600|3680|Kendor Kabonka@1453@A|1468:2,2692:1|Cooking Fire
7755|Bristle Whisker Catfish|4593|1|100|140|180|v|1200|6330|Lindea Rabonne@1424@A;Derak Nightfall@1416@H|6308:1|Cooking Fire
6418|Crispy Lizard Tail|5479|2|100|140|180|v|400|5488|Tari'qa@1413@H|5470:1,2692:1|Cooking Fire
2547|Redridge Goulash|1082|1|100|135|175|v|800|2699|Kendor Kabonka@1453@A|1081:1,1080:1|Cooking Fire
1249958|Royal Tea|249866|1|100|105|125|o|0|249880||1179:1,785:2|Cooking Fire
2549|Seasoned Wolf Kabob|1017|3|100|140|180|v|1600|2701|Kendor Kabonka@1453@A|1015:2,2678:1|Cooking Fire
1249964|Slimy Smoothie|249872|1|100|105|120|v|2500|249886|Aza'bek@1413@H;Kalsey Sanden@1433@A|1179:1,2678:2,3174:1|Cooking Fire
3397|Big Bear Steak|3726|1|110|150|190|v|1600|3734|Ulthaan@1440@A;Super-Seller 680@1443@H|3730:1,2692:1|Cooking Fire
3377|Gooey Spider Cake|3666|1|110|150|190|v|1600|3683|Kendor Kabonka@1453@A|2251:2,2692:1|Cooking Fire
6419|Lean Venison|5480|2|110|150|190|v|1200|5489|Ulthaan@1440@A;Vendor-Tron 1000@1443@H|5471:1,2678:4|Cooking Fire
2548|Succulent Pork Ribs|2685|1|110|130|170|v|400|2700|Kendor Kabonka@1453@A|2677:2,2692:1|Cooking Fire
3373|Crocolisk Gumbo|3664|1|120|160|200|v|1600|3681|Kendor Kabonka@1453@A|3667:1,2692:1|Cooking Fire
6500|Goblin Deviled Clams|5527|1|125|165|205|t|300|0||5504:1,2692:1|Cooking Fire
3398|Hot Lion Chops|3727|1|125|175|215|v|1800|3735|Zargh@1413@H;Vendor-Tron 1000@1443@A|3731:1,2692:1|Cooking Fire
15853|Lean Wolf Steak|12209|1|125|165|205|v|1600|12227|Super-Seller 680@1443@A;Super-Seller 680@1443@H|1015:1,2678:1|Cooking Fire
1249965|Mrrggl Smrrthle|249873|1|125|135|145|v|3125|249887|Aza'bek@1413@H;Kalsey Sanden@1433@A|1205:1,2692:2,1468:1|Cooking Fire
1249959|Root Tea|249867|1|125|155|185|o|0|249881||1205:1,3357:2|Cooking Fire
3376|Curiously Tasty Omelet|3665|1|130|170|210|v|1600|3682|Kendor Kabonka@1453@A;Nerrist@1434@H|3685:1,2692:1|Cooking Fire
1262978|Cookie's Feast|279957|1|140|145|145|o|0|273102||12037:2,12204:1,3713:1|
24418|Heavy Crocolisk Stew|20074|1|150|160|200|v|2000|20075|Ogg'marr@1413@H|3667:2,3713:1|Cooking Fire
3399|Tasty Lion Steak|3728|1|150|190|230|o|0|3736||3731:2,3713:1|Cooking Fire
4094|Barbecued Buzzard Wing|4457|1|175|215|255|t|500|4609||3404:1,2692:1|Cooking Fire
1250151|Bear Brisket|250074|1|175|200|220|o|0|250182||3730:2,2692:3|Cooking Fire
15863|Carrion Surprise|12213|1|175|215|255|v|5000|12232|Banalash@1435@H;Vendor-Tron 1000@1443@A|12037:1,2692:1|Cooking Fire
7213|Giant Clam Scorcho|6038|1|175|215|255|v|5000|6039|Kelsey Yance@1434@A;Kelsey Yance@1434@H|4655:1,2692:1|Cooking Fire
1250155|Giant Scrambled Eggs|250078|1|175|195|220|o|0|250186||12207:2,2692:4|Cooking Fire
13028|Goldthorn Tea|10841|4|175|215|255|t|0|0||3821:1,159:1|Cooking Fire
15856|Hot Wolf Ribs|13851|1|175|215|255|v|5000|12229|Vivianna@1444@A;Sheendra Tallgrass@1444@H|12203:1,2692:1|Cooking Fire
15861|Jungle Stew|12212|2|175|215|255|v|3000|12231|Corporal Bluth@1434@A;Nerrist@1434@H|12202:1,159:1,4536:2|Cooking Fire
20916|Mithril Headed Trout|8364|1|175|215|255|v|2200|17062|Lindea Rabonne@1424@A;Kelsey Yance@1434@H|8365:1|Cooking Fire
15865|Mystery Stew|12214|1|175|215|255|v|3000|12233|Helenia Olden@1445@A;Super-Seller 680@1443@H|12037:1,2596:1|Cooking Fire
15855|Roast Raptor|12210|1|175|215|255|v|5000|12228|Corporal Bluth@1434@A;Nerrist@1434@H|12184:1,2692:1|Cooking Fire
7828|Rockscale Cod|4594|1|175|190|230|v|2200|6369|Lindea Rabonne@1424@A;Kelsey Yance@1434@H|6362:1|Cooking Fire
25954|Sagefish Delight|21217|1|175|215|255|v|5000|21219|Micha Yance@1424@A;Derak Nightfall@1416@H|21153:1,2692:1|Cooking Fire
3400|Soothing Turtle Bisque|3729|1|175|215|255|o|0|3737||3712:1,3713:1|Cooking Fire
1249966|Calcified Smoothie|249874|1|180|185|195|v|4500|249888|Aza'bek@1413@H;Kalsey Sanden@1433@A|1708:1,2692:3,5637:1|Cooking Fire
1250150|Raging Raptor Ribs|250073|1|180|280|310|o|0|250181||12184:2,2692:3|Cooking Fire
1249960|Triage Tea|249868|1|180|195|235|o|0|249882||1708:1,3818:2|Cooking Fire
1295834|Plain Ol' Paletusk|274976|1|185|200|230|v|2000|274977|Na'zok@2548@H;Martha Wellsworth@2548@A|769:2,2678:1|Cooking Fire
1295805|Briny Seafood Stew|274971|1|200|220|240|v|2000|274972|Fimbo Greasemitz@2548@A;Fimbo Greasemitz@2548@H|730:2,12206:1,2692:1|Cooking Fire
15906|Dragonbreath Chili|12217|1|200|240|280|v|7000|12239|Ogg'marr@1413@H;Helenia Olden@1445@A|12037:1,4402:1,2692:1|Cooking Fire
1291341|Expert Campfire|279974|1|200|205|205|o|0|273101||272941:1|Flint and Tinder
15910|Heavy Kodo Stew|12215|2|200|240|280|v|7000|12240|Janet Hommers@1442@A;Kireena@1443@H|12204:2,3713:1,159:1|Cooking Fire
1249967|Spicy Smoothie|249875|1|200|215|225|v|5000|249889|Aza'bek@1413@H;Kalsey Sanden@1433@A|1645:1,3713:3,4402:1|Cooking Fire
21175|Spider Sausage|17222|1|200|240|280|t|4000|0||12205:2|Cooking Fire
1249961|Sunny Tea|249869|1|200|220|250|o|0|249883||1645:1,8838:2|Cooking Fire
1247741|Spinefin Halibut|8957|1|210|210|220|o|0|0||8959:1|Cooking Fire
18239|Cooked Glossy Mightfish|13927|1|225|265|305|v|16000|13940|Kelsey Yance@1434@A;Kelsey Yance@1434@H|13754:1,3713:1|Cooking Fire
18241|Filet of Redgill|13930|1|225|265|305|v|16000|13941|Kelsey Yance@1434@A;Kelsey Yance@1434@H|13758:1|Cooking Fire
15933|Monster Omelet|12218|1|225|265|305|v|12000|16110|Malygen@1448@A;Bale@1439@H|12207:1,3713:2|Cooking Fire
1319313|Plated Armorfish|286152|1|225|245|255|o|0|286153||13890:1,3713:1|Cooking Fire
1250153|Raptor Rouladen|250076|1|225|230|245|o|0|250184||12184:2,2692:4|Cooking Fire
1250142|Savory Stag Sliders|250065|1|225|230|245|v|20000|250173|Qia@1452@A;Qia@1452@H|5471:2,2692:3|Cooking Fire
15915|Spiced Chili Crab|12216|1|225|265|305|v|12000|16111|Banalash@1435@H;Kriggon Talsone@1436@A|12206:1,2692:2|Cooking Fire
18238|Spotted Yellowtail|6887|1|225|265|305|v|16000|13939|Gikkix@1446@A;Gikkix@1446@H|4603:1|Cooking Fire
22480|Tender Wolf Steak|18045|1|225|265|305|v|12000|18046|Truk Wildbeard@1424@A;Innkeeper Fizzgrimble@1446@H|12208:1,3713:1|Cooking Fire
20626|Undermine Clam Chowder|16766|2|225|265|305|v|3000|16767|Jabbey@1446@A;Jabbey@1446@H|7974:2,2692:1,1179:1|Cooking Fire
18240|Grilled Squid|13928|1|240|280|320|v|16000|13942|Gikkix@1446@A;Gikkix@1446@H|13755:1,3713:1|Iron Oven
18242|Hot Smoked Bass|13929|1|240|280|320|v|16000|13943|Kelsey Yance@1434@A;Kelsey Yance@1434@H|13756:1,2692:2|Iron Oven
1225759|Filet o' Flank|238638|2|250|260|280|o|0|238646||12203:2,239016:1|Cooking Fire
18243|Nightfin Soup|13931|1|250|290|330|v|20000|13945|Gikkix@1446@A;Gikkix@1446@H|13759:1,159:1|Cooking Fire
18244|Poached Sunscale Salmon|13932|1|250|290|330|v|20000|13946|Gikkix@1446@A;Gikkix@1446@H|13760:1|Iron Oven
1225758|Prowler Steak|238637|2|250|260|280|o|0|238645||12202:2,239016:1|Cooking Fire
1249962|Sage's Tea|249870|1|250|260|290|o|0|249884||8766:1,13465:2|Cooking Fire
1225760|Sunrise Omelette|238639|2|250|260|280|o|0|238647||12207:2,239016:1|Cooking Fire
1249968|Wicked Smoothie|249876|1|250|255|270|v|6250|249890|Aza'bek@1413@H;Kalsey Sanden@1433@A|8766:1,3713:4,8146:1|Cooking Fire
18247|Baked Salmon|13935|1|275|315|355|v|20000|13949|Vivianna@1444@A;Sheendra Tallgrass@1444@H|13889:1,3713:1|Iron Oven
1250144|Bat Hachee|250067|1|275|280|310|o|0|250175||12223:3,3713:2|Iron Oven
1250147|Bear Bruscitti|250070|1|275|280|310|o|0|250178||3730:3,3713:3|Iron Oven
1250158|Clam Linguine|250081|1|275|280|310|o|0|250189||7974:3,3713:4|Iron Oven
1250146|Flank au Poivre|250069|1|275|285|315|o|0|250177||12203:3,3713:3|Iron Oven
18245|Lobster Stew|13933|1|275|315|355|v|20000|13947|Vivianna@1444@A;Sheendra Tallgrass@1444@H|13888:1,159:1|Iron Oven
18246|Mightfish Steak|13934|1|275|315|355|v|20000|13948|Vivianna@1444@A;Sheendra Tallgrass@1444@H|13893:1,2692:1,3713:1|Iron Oven
1250152|Prehistoric Pulled Raptor|250075|1|275|280|310|o|0|250183||12184:3,3713:4|Iron Oven
22761|Runn Tum Tuber Surprise|18254|1|275|315|355|o|0|18267||18255:1,3713:1|Cooking Fire
1250145|Savory Turtle Stew|250068|1|275|280|310|o|0|250176||3712:3,3713:3|Iron Oven
1250143|Soaring Pamplona|250066|1|275|280|310|o|0|250174||3404:3,3713:3|Iron Oven
1250148|Steaming Stag Steak|250071|1|275|280|310|o|0|250179||5471:3,3713:4|Iron Oven
1294014|Sweetpaw Jam|267341|1|275|280|285|v|5000|274415|Dala Fairmaw@2482@A;Dala Fairmaw@2482@H|249796:3,3713:1|Iron Oven
1250149|Swiftstrike Steak|250072|1|275|280|310|o|0|250180||12202:3,3713:2|Iron Oven
1225763|Grand Lobster Banquet|238642|1|280|290|310|o|0|238650||13888:12,3712:4,3404:3,239017:1|Cooking Fire
1225762|Specklefin Feast|238641|1|280|290|310|o|0|238649||4603:12,12184:4,6362:3,239017:1|Cooking Fire
24801|Smoked Desert Dumplings|20452|1|285|325|365|t|0|0||20424:1,3713:1|Iron Oven
25659|Dirge's Kickin' Chimaerok Chops|21023|5|300|325|365|o|0|21025||2692:1,9061:1,8150:1,21024:1|Iron Oven
1263067|Iron Oven|279982|1|300|300|300|o|0|273115||10284:10,159:5,3713:4|
470370|Smoked Redgill|232438|1|300|325|365|o|0|232443||13758:1|Cooking Fire
]==]
R[186] = [==[
1213638|Smelt Obsidian-Infused Thorium Bar|234003|1||315|330|o|0|0||12655:2,22203:2|Forge
2657|Smelt Copper|2840|1|1|25|70|a|0|0||2770:1|Forge
1230161|Lodestone|279960|1|20|20|20|t|100|0||2835:1,2840:1|
2659|Smelt Bronze|2841|2|65|65|115|t|200|0||2840:1,3576:1|Forge
3304|Smelt Tin|3576|1|65|50|75|t|50|0||2771:1|Forge
2658|Smelt Silver|2842|1|75|100|125|t|200|0||2775:1|Forge
3307|Smelt Iron|3575|1|125|130|140|t|500|0||2772:1|Forge
1262975|Rock Garden|279948|1|140|140|140|o|0|273097||2838:2,2772:1,2842:1|
3308|Smelt Gold|3577|1|155|170|185|t|2500|0||2776:1|Forge
3569|Smelt Steel|3859|1|165|165|165|t|2500|0||3575:1,3857:1|Forge
10097|Smelt Mithril|3860|1|175|175|175|t|5000|0||3858:1|Forge
14891|Smelt Dark Iron|11371|1|230|230|230|o|0|0||11370:8|Black Forge
10098|Smelt Truesilver|6037|1|230|230|230|t|10000|0||7911:1|Forge
16153|Smelt Thorium|12359|1|250|250|250|t|20000|0||10620:1|Forge
1249637|Smelt Azerothium|249726|1|275|275|275|t|50000|0||249426:2,3857:1|Forge
1263071|Molten Foundry|279952|1|300|300|300|o|0|273122||12359:5,12365:2,6037:1|
1306126|Smelt Heavy Thorium|251291|1|300|300|315|t|50000|0||248815:1|Molten Foundry
22967|Smelt Elementium|17771|1|310|310|320|o|0|0||18562:1,12360:10,17010:1,18567:3|Forge
]==]
R[197] = [==[
439088|Black Mageweave Leggings|217247|1||220|250|o|0|0||4339:2,4291:3|
439086|Black Mageweave Vest|217246|1||220|250|o|0|0||4339:2,4291:3|
8778|Boots of Darkness|7027|1||135|165|o|0|0||4305:3,2319:2,6048:1,2321:2|
439098|Crimson Silk Belt|217255|1||195|225|o|0|0||4305:4,7071:1,2604:2,4291:1|
1214306|Dreamscale Bracers|234484|1||320|340|o|0|0||14048:30,20381:4,12803:4,14342:4,14227:6|
1214307|Dreamscale Mitts|234485|1||320|340|o|0|0||14048:30,20381:5,12803:4,14342:4,14227:6|
439100|Earthen Vest|217256|1||190|220|o|0|0||4305:3,7067:1,2321:2|
7636|Green Woolen Robe|6243|1||90|125|o|0|0||2997:3,2321:2,2605:1|
439094|Long Silken Cloak|217252|1||205|235|o|0|0||4305:4,3827:1,4291:1|
1213742|Sylvan Crown|234315|1||315|345|o|0|0||14048:4,14342:4,12803:3,14227:3,19726:4|
1213740|Sylvan Shoulders|234312|1||315|345|o|0|0||14048:4,12803:4,14227:4,19726:3|
1213744|Sylvan Vest|234317|1||315|345|o|0|0||14048:4,19726:3,12803:2,14227:3,14342:4|
461692|Synthetic Gordok Ogre Suit|227855|1||285|295|o|0|0||8170:4,14048:2,18240:1,14341:1|
2963|Bolt of Linen Cloth|2996|1|1|25|50|a|0|0||2589:2|
3915|Brown Linen Shirt|4344|1|1|35|60|a|0|0||2996:1,2320:1|
2387|Linen Cloak|2570|1|1|35|60|a|0|0||2996:1,2320:1|
12044|Simple Linen Pants|10045|1|1|40|60|a|0|0||2996:1,2320:1|
2393|White Linen Shirt|2576|1|1|35|60|t|25|0||2996:1,2320:1,2324:1|
3755|Linen Bag|4238|1|5|30|65|a|100|0||2996:3,2320:3|
1257013|Linen Reagent Bag|253664|1|5|30|65|v|150|253665|Alexandra Bolero@1453@A;Mallen Swain@1416@H|2996:6,2320:6|
2385|Brown Linen Vest|2568|1|10|45|70|t|50|0||2996:1,2320:1|
8776|Linen Belt|7026|1|15|50|85|t|50|0||2996:1,2320:1|
1229504|Faction Banner|279972|1|20|20|20|t|100|0||2996:1,2320:1|
1263425|Faction Banner|279973|1|20|20|20|t|100|0||2996:1,2320:1|
12045|Simple Linen Boots|10046|1|20|50|85|t|50|0||2996:2,2318:1,2320:1|
2394|Blue Linen Shirt|2577|1|25|50|85|t|50|0||2996:2,2320:1,6260:1|
3914|Brown Linen Pants|4343|1|25|50|85|t|50|0||2996:2,2320:1|
7623|Brown Linen Robe|6238|1|25|50|85|t|50|0||2996:3,2320:1|
3840|Heavy Linen Gloves|4307|1|25|50|85|t|100|0||2996:2,2320:1|
2389|Red Linen Robe|2572|1|25|50|85|o|0|2598||2996:3,2320:2,2604:2|
2392|Red Linen Shirt|2575|1|25|50|85|t|50|0||2996:2,2320:1,2604:1|
8465|Simple Dress|6786|1|25|50|85|t|50|0||2996:2,2320:1,6260:1,2324:1|
7624|White Linen Robe|6241|1|25|50|85|t|50|0||2996:3,2320:1,2324:1|
7630|Blue Linen Vest|6240|1|35|60|95|v|200|6270|Tharynn Bouden@1429@A;Borya@1454@H|2996:3,2320:1,6260:1|
3841|Green Linen Bracers|4308|1|35|60|95|t|200|0||2996:3,2320:2,2605:1|
1257368|Novice Arcanist's Sash|253885|1|35|55|55|t|500|253886||2996:8,2321:2,2455:2|
1257369|Novice Ardent's Sash|253887|1|35|55|55|t|500|253888||2996:12,2321:2,118:2|
7629|Red Linen Vest|6239|1|35|60|95|o|0|6271||2996:3,2320:1,2604:1|
2397|Reinforced Linen Cape|2580|1|35|60|95|t|200|0||2996:2,2320:3|
2395|Barbaric Linen Vest|2578|1|40|65|100|t|300|0||2996:4,2318:1,2321:1|
2396|Green Linen Shirt|2579|1|40|65|100|t|200|0||2996:3,2321:1,2605:1|
2386|Linen Boots|2569|1|40|65|100|t|200|0||2996:3,2320:1,2318:1|
7633|Blue Linen Robe|6242|1|45|70|105|v|300|6272|Drake Lindgren@1429@A;Wrahk@1413@H|2996:4,2320:2,6260:2|
3842|Handstitched Linen Britches|4309|1|45|70|105|t|300|0||2996:4,2321:2|
1301466|Azure Stormsewn Cord|277037|1|50|55|60|v|950|276973|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:3,2320:3|
1301464|Azure Stormsewn Cuffs|277035|1|50|55|60|v|950|276971|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:3,2320:3|
1301442|Cloudy Stormsewn Cord|277013|1|50|55|60|v|950|276949|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:3,2320:3|
1301440|Cloudy Stormsewn Cuffs|277011|1|50|55|60|v|950|276947|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:3,2320:3|
6686|Red Linen Bag|5762|1|50|75|110|v|200|5771|Gina MacGregor@1436@A;Mahu@1456@H|2996:4,2321:1,2604:1|
12046|Simple Kilt|10047|1|50|75|110|t|300|0||2996:4,2321:1|
3757|Woolen Bag|4240|1|50|75|110|t|200|0||2997:3,2321:1|
1301465|Azure Stormsewn Handwraps|277036|1|55|60|65|v|1100|276972|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:4,2320:4|
1301469|Azure Stormsewn Shoes|277039|1|55|60|65|v|1100|276975|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:4,2320:3|
2964|Bolt of Woolen Cloth|2997|1|55|70|85|t|100|0||2592:3|
1301441|Cloudy Stormsewn Handwraps|277012|1|55|60|65|v|1100|276948|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:4,2320:4|
1301444|Cloudy Stormsewn Shoes|277015|1|55|60|65|v|1100|276951|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:4,2320:3|
3845|Soft-soled Linen Boots|4312|1|55|80|115|t|300|0||2996:5,2318:2,2321:1|
2402|Woolen Cape|2584|1|55|80|115|t|250|0||2997:1,2321:1|
1301468|Azure Stormsewn Leggings|277038|1|60|65|70|v|1250|276974|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:5,2320:2|
1301463|Azure Stormsewn Vest|277034|1|60|65|70|v|1250|276970|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:5,2320:2|
1301443|Cloudy Stormsewn Leggings|277014|1|60|65|70|v|1250|276950|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:5,2320:2|
1301439|Cloudy Stormsewn Vest|277010|1|60|65|70|v|1250|276946|Vayn Moongaze@2521@A;Vayn Moongaze@2521@H|2996:5,2320:2|
1257372|Flame Boots|253893|1|60|85|120|v|1500|253894|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:8,2321:2,249409:2,6371:1|
2399|Green Woolen Vest|2582|1|60|85|120|t|300|0||2997:2,2321:2,2605:1|
3843|Heavy Woolen Gloves|4310|1|60|85|120|t|400|0||2997:3,2321:1|
1257374|Pearly Boots|253897|1|60|85|120|v|1500|253898|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:8,2321:2,249409:2,5498:1|
1257370|Pristine Boots|253889|1|60|85|120|v|1500|253890|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:8,2321:2,249409:2,249427:1|
1257373|Shadow Boots|253895|1|60|85|120|v|1500|253896|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:8,2321:2,249409:2,1210:1|
1257375|Shining Boots|253899|1|60|85|120|v|1500|253900|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:8,2321:2,249409:2,249391:1|
1257371|Silky Boots|253891|1|60|85|120|v|1500|253892|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:8,2321:2,249409:2,3182:1|
12047|Colorful Kilt|10048|1|70|95|130|o|0|10316||2997:5,2604:3,2321:1|
6521|Pearl-clasped Cloak|5542|1|70|95|130|t|400|0||2997:3,2321:2,5498:1|
2401|Woolen Boots|2583|1|70|95|130|t|300|0||2997:4,2321:2,2318:2|
1257017|Woolen Reagent Bag|253667|1|70|75|110|v|250|253668|Alexandra Bolero@1453@A;Mallen Swain@1416@H|2997:3,2321:1,249409:1|
7639|Blue Overalls|6263|1|75|100|135|v|400|6274|Gina MacGregor@1436@A;Mallen Swain@1416@H|2997:4,2321:2,6260:2|
1257378|Filigreed Flame Gown|253905|1|75|80|80|o|0|253906||2997:8,2321:4,249409:2,6371:2|
1257380|Filigreed Pearly Gown|253909|1|75|80|80|o|0|253910||2997:8,2321:4,249409:2,5498:2|
1257376|Filigreed Pristine Gown|253901|1|75|80|80|o|0|253902||2997:8,2321:4,249409:2,249427:2|
1257379|Filigreed Shadow Gown|253907|1|75|80|80|o|0|253908||2997:8,2321:4,249409:2,1210:2|
1257381|Filigreed Shining Gown|253911|1|75|80|80|o|0|253912||2997:8,2321:4,249409:2,249391:2|
1257377|Filigreed Silky Gown|253903|1|75|80|80|o|0|253904||2997:8,2321:4,249409:2,3182:2|
1257384|Flame Gloves|253917|1|75|100|135|v|1875|253918|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:6,2321:4,249409:3,6371:2|
3758|Green Woolen Bag|4241|1|75|100|135|o|0|4292||2997:5,2605:1,2321:1|
1257386|Pearly Gloves|253921|1|75|100|135|v|1875|253922|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:6,2321:4,249409:3,5498:2|
1257382|Pristine Gloves|253913|1|75|100|135|v|1875|253914|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:6,2321:4,249409:3,249427:2|
3847|Red Woolen Boots|4313|1|75|80|115|o|0|4345||2997:4,2318:2,2321:1,2604:2|
1257385|Shadow Gloves|253919|1|75|100|135|v|1875|253920|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:6,2321:4,249409:3,1210:2|
1257387|Shining Gloves|253923|1|75|100|135|v|1875|253924|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:6,2321:4,249409:3,249391:2|
1257383|Silky Gloves|253915|1|75|100|135|v|1875|253916|Jim'bek@1413@H;Mivin Shadowweave@1433@A|2997:6,2321:4,249409:3,3182:2|
2403|Gray Woolen Robe|2585|1|80|105|140|o|0|2601||2997:4,2321:3,4340:1|
2406|Gray Woolen Shirt|2587|1|80|90|110|t|200|0||2997:2,2321:1,4340:1|
3844|Heavy Woolen Cloak|4311|1|80|105|140|o|0|4346||2997:3,2321:2,5498:2|
3848|Double-stitched Woolen Shoulders|4314|1|85|110|145|t|500|0||2997:3,2321:2|
1257390|Flame Sash|253929|1|85|110|145|v|2125|253930|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:8,2321:4,249409:3,6371:3|
3850|Heavy Woolen Pants|4316|1|85|110|145|t|500|0||2997:5,2321:4|
1257392|Pearly Sash|253933|1|85|110|145|v|2125|253934|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:8,2321:4,249409:3,5498:3|
1257388|Pristine Sash|253925|1|85|110|145|v|2125|253926|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:8,2321:4,249409:3,249427:3|
1257391|Shadow Sash|253931|1|85|110|145|v|2125|253932|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:8,2321:4,249409:3,1210:3|
1257393|Shining Sash|253935|1|85|110|145|v|2125|253936|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:8,2321:4,249409:3,249391:3|
1257389|Silky Sash|253927|1|85|110|145|v|2125|253928|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:8,2321:4,249409:3,3182:3|
3866|Stylish Red Shirt|4330|1|85|110|145|t|250|0||2997:3,2604:2,2321:1|
8467|White Woolen Dress|6787|1|85|110|145|t|250|0||2997:3,2324:4,2321:1|
7643|Greater Adept's Robe|6264|1|90|115|150|v|800|6275|Jennabink Powerseam@1437@A;Ranik@1413@H|2997:5,2321:3,2604:3|
6688|Red Woolen Bag|5763|1|90|115|150|v|500|5772|Amy Davenport@1433@A;Mahu@1456@H|2997:5,2604:1,2321:1|
3849|Reinforced Woolen Shoulders|4315|1|95|120|155|o|0|4347||2997:6,2319:2,2321:2|
7892|Stylish Blue Shirt|6384|1|95|120|155|o|0|6390||2997:4,6260:2,4340:1,2321:1|
7893|Stylish Green Shirt|6385|1|95|120|155|o|0|6391||2997:4,2605:2,4340:1,2321:1|
3839|Bolt of Silk Cloth|4305|1|100|110|120|t|500|0||4306:4|
1257396|Filigreed Flame Leggings|253941|1|100|105|105|o|0|253942||4305:8,2321:4,249409:2,6371:4|
1257398|Filigreed Pearly Leggings|253945|1|100|105|105|o|0|253946||4305:8,2321:4,249409:2,5498:4|
1257394|Filigreed Pristine Leggings|253937|1|100|105|105|o|0|253938||4305:8,2321:4,249409:2,249427:4|
1257397|Filigreed Shadow Leggings|253943|1|100|105|105|o|0|253944||4305:8,2321:4,249409:2,1210:4|
1257399|Filigreed Shining Leggings|253947|1|100|105|105|o|0|253948||4305:8,2321:4,249409:2,249391:4|
1257395|Filigreed Silky Leggings|253939|1|100|105|105|o|0|253940||4305:8,2321:4,249409:2,3182:4|
1257402|Flame Circlet|253953|1|100|125|160|v|2500|253954|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:10,4291:2,249409:4,6371:4,2842:1,11082:2|
1257404|Pearly Circlet|253957|1|100|125|160|v|2500|253958|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:10,4291:2,249409:4,5498:4,2842:1,11082:2|
3868|Phoenix Gloves|4331|1|100|125|160|o|0|4348||2997:4,5500:1,2321:4,2324:2|
3851|Phoenix Pants|4317|1|100|125|160|o|0|4349||2997:6,5500:1,2321:3|
1257400|Pristine Circlet|253949|1|100|125|160|v|2500|253950|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:10,4291:2,249409:4,249427:4,2842:1,11082:2|
1257403|Shadow Circlet|253955|1|100|125|160|v|2500|253956|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:10,4291:2,249409:4,1210:4,2842:1,11082:2|
1257405|Shining Circlet|253959|1|100|125|160|v|2500|253960|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:10,4291:2,249409:4,249391:4,2842:1,11082:2|
1257401|Silky Circlet|253951|1|100|125|160|v|2500|253952|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:10,4291:2,249409:4,3182:4,2842:1,11082:2|
3855|Spidersilk Boots|4320|1|100|125|160|t|750|0||4305:2,2319:4,3182:4,5500:1|
3852|Gloves of Meditation|4318|1|105|125|155|t|750|0||2997:4,2321:3,3383:1|
3869|Bright Yellow Shirt|4332|1|110|120|130|v|800|14627|Danielle Zipstitch@1431@A|4305:1,4341:1,2321:1|
1257408|Flame Gown|253965|1|110|130|160|v|2750|253966|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:12,4291:2,249409:6,6371:6,2842:2,11082:2|
6690|Lesser Wizard's Robe|5766|1|110|130|160|t|1000|0||4305:2,2321:2,3182:2|
1257410|Pearly Gown|253969|1|110|130|160|v|2750|253970|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:12,4291:2,249409:6,5498:6,2842:2,11082:2|
1257406|Pristine Gown|253961|1|110|130|160|v|2750|253962|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:12,4291:2,249409:6,249427:6,2842:2,11082:2|
1257409|Shadow Gown|253967|1|110|130|160|v|2750|253968|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:12,4291:2,249409:6,1210:6,2842:2,11082:2|
1257411|Shining Gown|253971|1|110|130|160|v|2750|253972|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:12,4291:2,249409:6,249391:6,2842:2,11082:2|
1257407|Silky Gown|253963|1|110|130|160|v|2750|253964|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:12,4291:2,249409:6,3182:6,2842:2,11082:2|
8758|Azure Silk Pants|7046|1|115|135|165|t|600|0||4305:4,6260:2,2321:3|
3856|Spider Silk Slippers|4321|1|115|135|160|o|0|4350||4305:3,3182:1,2321:2|
3854|Azure Silk Gloves|4319|1|120|140|170|v|1000|7114|Wenna Silkbeard@1437@A;Kireena@1443@H|4305:3,4234:2,6260:2,2321:2|
8760|Azure Silk Hood|7048|1|120|130|140|t|600|0||4305:2,6260:2,2321:1|
3870|Dark Silk Shirt|4333|1|120|130|140|v|1100|6401|Mallen Swain@1416@H;Sheri Zipstitch@1431@A|4305:2,4340:2,2321:1|
8780|Hands of Darkness|7047|1|120|140|170|o|0|7092||4305:3,4234:2,6048:2,2321:2|
3859|Azure Silk Vest|4324|1|125|145|175|t|750|0||4305:5,6260:4|
1257415|Filigreed Flame Circlet|253979|1|125|130|130|o|0|253980||4305:8,2321:4,249409:2,6371:6|
1257417|Filigreed Pearly Circlet|253983|1|125|130|130|o|0|253984||4305:8,2321:4,249409:2,5498:6|
1257413|Filigreed Pristine Circlet|253975|1|125|130|130|o|0|253976||4305:8,2321:4,249409:2,249427:6|
1257416|Filigreed Shadow Circlet|253981|1|125|130|130|o|0|253982||4305:8,2321:4,249409:2,1210:6|
1257418|Filigreed Shining Circlet|253985|1|125|130|130|o|0|253986||4305:8,2321:4,249409:2,249391:6|
1257414|Filigreed Silky Circlet|253977|1|125|130|130|o|0|253978||4305:8,2321:4,249409:2,3182:6|
1257421|Flame Leggings|253991|1|125|145|175|v|3125|253992|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:14,2321:3,249409:8,6371:8,2842:2,11082:3|Spinning Wheel
1257423|Pearly Leggings|253995|1|125|145|175|v|3125|253996|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:14,2321:3,249409:8,5498:8,2842:2,11082:3|Spinning Wheel
428424|Phoenix Bindings|210781|1|125|125|150|o|0|211247||2997:6,814:2,2321:2|Cooking Fire
1257419|Pristine Leggings|253987|1|125|145|175|v|3125|253988|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:14,2321:3,249409:8,249427:8,2842:2,11082:3|Spinning Wheel
6692|Robes of Arcana|5770|1|125|145|175|o|0|5773||4305:4,2321:2,3182:2|
1257422|Shadow Leggings|253993|1|125|145|175|v|3125|253994|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:14,2321:3,249409:8,1210:8,2842:2,11082:3|Spinning Wheel
1257424|Shining Leggings|253997|1|125|145|175|v|3125|253998|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:14,2321:3,249409:8,249391:8,2842:2,11082:3|Spinning Wheel
8762|Silk Headband|7050|1|125|135|145|t|750|0||4305:3,2321:2|
1257412|Silk Reagent Bag|253973|1|125|135|140|v|1000|253974|Molkar@1443@A;Molkar@1443@H|4305:3,4234:2,2321:3,249409:3|
1257420|Silky Leggings|253989|1|125|145|175|v|3125|253990|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4305:14,2321:3,249409:8,3182:8,2842:2,11082:3|Spinning Wheel
3813|Small Silk Pack|4245|1|125|145|175|t|800|0||4305:3,4234:2,2321:3|
8782|Truefaith Gloves|7049|1|125|145|175|o|0|7091||4305:3,4234:2,929:4,2321:1|
8483|White Swashbuckler's Shirt|6795|1|125|135|145|t|500|0||4305:3,2324:2,4291:1|
3857|Enchanter's Cowl|4322|1|130|150|180|v|1000|14630|Xizk Goodstitch@1434@A;Xizk Goodstitch@1434@H|4305:3,2321:2,4337:2|
8784|Green Silk Armor|7065|1|130|150|180|o|0|7090||4305:5,2605:2,4291:1|
8764|Earthen Vest|7051|1|135|155|185|t|900|0||4305:3,7067:1,2321:2|
3871|Formal White Shirt|4334|1|135|145|155|t|500|0||4305:3,2324:2,2321:1|
3858|Shadow Hood|4323|1|135|155|185|o|0|4351||4305:4,4291:1,3824:1|
8766|Azure Silk Belt|7052|1|140|160|190|t|1000|0||4305:4,7070:1,6260:2,2321:2,7071:1|
8786|Azure Silk Cloak|7053|1|140|160|190|v|1500|7089|Jun'ha@1417@H;Brienna Starglow@1441@A|4305:3,6260:2,2321:2|
3865|Bolt of Mageweave|4339|1|140|145|150|t|1000|0||4338:5|
3860|Boots of the Enchanter|4325|1|140|160|190|o|0|4352||4305:4,4291:1,4337:2|
8772|Crimson Silk Belt|7055|1|140|160|190|t|1000|0||4305:4,7071:1,2604:2,4291:1|
1257425|Earthen Leggings|253999|1|140|160|190|o|0|254000||4305:4,7067:1,2321:2|
6693|Green Silk Pack|5764|1|140|160|190|o|0|5774||4305:5,4234:3,2321:3,2605:1|
8489|Red Swashbuckler's Shirt|6796|1|140|150|160|t|750|0||4305:3,2604:2,4291:1|
1263032|Spinning Wheel|279943|1|140|140|140|o|0|273099||4470:2,4305:5,2321:3|
12093|Tuxedo Jacket|10036|1|140|155|185|v|5000|10326|Millie Gregorian@1458@H;Outfitter Eric@1455@A|4339:5,8343:3|
12089|Tuxedo Pants|10035|1|140|205|215|v|4500|10323|Millie Gregorian@1458@H;Outfitter Eric@1455@A|4339:4,8343:3|
12091|White Wedding Dress|10040|1|140|145|155|v|10000|10325|Alexandra Bolero@1453@A;Mahu@1456@H|4339:5,8343:3,2324:1|
8789|Crimson Silk Cloak|7056|1|145|165|195|v|1200|7087|Xizk Goodstitch@1434@A;Xizk Goodstitch@1434@H|4305:5,2604:2,6371:2,4291:1|
1257432|Earthen Silk Slippers|254013|1|145|165|195|o|0|254014||4305:4,7067:1,2321:2,4234:2|
8774|Green Silken Shoulders|7057|1|145|165|195|t|1000|0||4305:5,4291:2|
3863|Spider Belt|4328|1|145|165|195|o|0|4353||4305:4,4337:2,7071:1|
6695|Black Silk Pack|5765|1|150|170|200|o|0|5775||4305:6,2325:1,2321:4|
1257429|Black Slippers|254007|1|150|145|145|t|1450|254008||4339:8,8343:4,249430:2,249409:2,7971:2|Spinning Wheel
8791|Crimson Silk Vest|7058|1|150|170|190|t|2500|0||4305:4,2604:2,2321:2|
1257433|Earthen Silk Hood|254015|1|150|170|200|o|0|254016||4305:4,7067:2,2321:2|
1257428|Fiery Slippers|254005|1|150|145|145|t|1450|254006||4339:8,8343:4,249430:2,249409:2,7077:2|Spinning Wheel
1257427|Frothing Slippers|254003|1|150|145|145|t|1450|254004||4339:8,8343:4,249430:2,249409:2,7079:2|Spinning Wheel
1257426|Gilded Slippers|254001|1|150|145|145|t|1450|254002||4339:8,8343:4,249430:2,249409:2,3577:2|Spinning Wheel
1257430|Golden Slippers|254009|1|150|145|145|t|1450|254010||4339:8,8343:4,249430:2,249409:2,13926:2|Spinning Wheel
435841|Invoker's Cord|215366|1|150|170|200|o|0|215369||4305:3,1210:1,2321:1,4340:1|
435848|Invoker's Mantle|215365|1|150|170|200|o|0|215370||4305:4,4340:4,2321:1,6260:4|
3861|Long Silken Cloak|4326|1|150|170|200|t|1000|0||4305:4,3827:1,4291:1|
1257431|Radiant Slippers|254011|1|150|145|145|t|1450|254012||4339:8,8343:4,249430:2,249409:2,11178:2|Spinning Wheel
3872|Rich Purple Silk Shirt|4335|1|150|160|170|o|0|4354||4305:4,4342:1,4291:1|
8795|Azure Shoulders|7060|1|155|175|205|o|0|7085||4305:6,7072:2,6260:2,4291:2|
8793|Crimson Silk Shoulders|7059|1|155|175|205|o|0|7084||4305:5,6371:2,2604:2,4291:2|
21945|Green Holiday Shirt|17723|1|155|165|175|o|0|17724||4305:5,2605:4,4291:1|
8770|Robe of Power|7054|1|155|175|205|t|1000|0||4339:2,7067:2,7070:2,7068:2,7069:2,4291:2|Spinning Wheel
8799|Crimson Silk Pantaloons|7062|1|160|180|200|t|3000|0||4305:4,2604:2,4291:2|
8797|Earthen Silk Belt|7061|1|160|180|210|o|0|7086||4305:5,7067:4,4234:4,7071:1,4291:2|
1257434|Earthen Silk Gloves|254017|1|160|180|210|o|0|254018||4305:5,7067:2,4291:2|
1257439|Black Handwraps|254027|1|165|185|215|v|4125|254028|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:12,8343:4,249430:2,249409:1,7971:4|Spinning Wheel
3873|Black Swashbuckler's Shirt|4336|1|165|175|185|v|1500|10728|Narkk@1434@A;Narkk@1434@H|4305:5,2325:1,4291:1|
1257435|Earthen Silk Cuffs|254019|1|165|185|215|o|0|254020||4305:4,7067:1,4291:1|
439102|Enchanter's Cowl|217257|1|165|185|215|o|0|217258||4305:3,2321:2,4337:2|
1257438|Fiery Handwraps|254025|1|165|185|215|v|4125|254026|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:12,8343:4,249430:2,249409:1,7077:4|Spinning Wheel
1257437|Frothing Handwraps|254023|1|165|185|215|v|4125|254024|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:12,8343:4,249430:2,249409:1,7079:4|Spinning Wheel
1257436|Gilded Handwraps|254021|1|165|185|215|o|0|254022||4339:12,8343:4,249430:2,249409:1,3577:4|Spinning Wheel
1257440|Golden Handwraps|254029|1|165|185|215|v|4125|254030|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:12,8343:4,249430:2,249409:1,13926:4|Spinning Wheel
3862|Icy Cloak|4327|1|165|185|215|v|1500|4355|Micha Yance@1424@A;Ghok'kah@1413@H|4339:3,4291:2,3829:1,4337:2|Spinning Wheel
1257441|Radiant Handwraps|254031|1|165|185|215|v|4125|254032|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:12,8343:4,249430:2,249409:1,11178:4|Spinning Wheel
3864|Star Belt|4329|1|165|185|215|o|0|4356||4339:4,4234:4,3864:1,7071:1,4291:1|
12049|Black Mageweave Leggings|9999|1|170|185|215|t|4000|0||4339:2,4291:3|
12048|Black Mageweave Vest|9998|1|170|185|215|t|4000|0||4339:2,4291:3|
8802|Crimson Silk Robe|7063|1|170|185|215|v|5000|7088|Vizzklick@1446@A;Vizzklick@1446@H|4305:8,7068:4,3827:2,2604:4,4291:1|
1257442|Earthen Silk Shoulders|254033|1|170|185|215|o|0|254034||4305:6,7067:2,4291:3|
1301540|Azure Stormsewn Cowl|277054|1|175|185|190|v|100000|276990|Archmage Alvareaux@1416@A|4305:7,11134:2,8343:1,6260:4|
1301541|Azure Stormsewn Epaulets|277055|1|175|185|190|v|100000|276991|Archmage Alvareaux@1416@A|4305:5,11134:1,8343:1,6260:3|
12050|Black Mageweave Robe|10001|1|175|190|220|t|4000|0||4339:3,8343:1|
439097|Boots of the Enchanter|217253|1|175|195|225|o|0|217254||4305:4,4291:1,4337:2|
1301532|Cloudy Stormsewn Cowl|277046|1|175|185|190|v|100000|276982|Sutara Plainstalker@1412@H|4305:7,11134:2,8343:1,2324:8|
1301533|Cloudy Stormsewn Epaulets|277047|1|175|185|190|v|100000|276983|Sutara Plainstalker@1412@H|4305:5,11134:1,8343:1,2324:6|
8804|Crimson Silk Gloves|7064|1|175|190|220|t|5000|0||4305:6,7068:2,6371:2,4304:2,2604:4,4291:2|
12052|Shadoweave Pants|10002|1|175|190|220|t|4500|0||4339:3,10285:2,8343:1|
12053|Black Mageweave Gloves|10003|1|180|195|225|t|5000|0||4339:2,8343:2|
12061|Orange Mageweave Shirt|10056|1|180|185|195|t|2500|0||4339:1,6261:1,8343:1|
12060|Red Mageweave Pants|10009|1|180|195|225|o|0|10302||4339:3,2604:2,8343:1|
12056|Red Mageweave Vest|10007|1|180|195|225|o|0|10300||4339:3,2604:2,8343:1|
12055|Shadoweave Robe|10004|1|180|195|225|t|4950|0||4339:3,10285:2,8343:1|
12059|White Bandit Mask|10008|1|180|185|195|o|0|10301||4339:1,2324:1,8343:1|
12064|Orange Martial Shirt|10052|1|185|190|200|v|3000|10311|Mahu@1456@H;Elynna@1457@A|4339:2,6261:2,8343:1|
12063|Stormcloth Gloves|10011|1|185|200|230|v|6875|254682|Molkar@1443@A;Molkar@1443@H|4339:3,7079:2,8343:2|
12062|Stormcloth Pants|10010|1|185|200|230|o|0|254681||4339:4,7079:2,8343:2|
1257447|Black Cord|254043|1|190|195|195|o|0|254044||4339:28,8343:4,249430:6,249409:4,7971:12|Spinning Wheel
12073|Black Mageweave Boots|10026|1|190|205|235|t|6000|0||4339:3,8343:2,4304:2|
12072|Black Mageweave Headband|10024|1|190|205|235|t|6000|0||4339:3,8343:2|
12074|Black Mageweave Shoulders|10027|1|190|205|235|t|6000|0||4339:3,8343:2|
12069|Cindercloth Robe|10042|1|190|205|235|t|5000|0||4339:5,7077:2,8343:2|
439093|Crimson Silk Shoulders|217250|1|190|210|240|o|0|217251||4305:5,6371:2,2604:2,4291:2|
12067|Dreamweave Gloves|10019|1|190|205|235|t|5000|0||4339:4,8153:4,10286:2,8343:2|Spinning Wheel
12070|Dreamweave Vest|10021|1|190|205|235|t|5000|0||4339:6,8153:6,10286:2,8343:2|Spinning Wheel
27658|Enchanted Mageweave Pouch|22246|1|190|205|235|v|6000|22307|Jessara Cordell@1453@A;Nata Dawnstrider@1456@H|4339:4,11137:4,8343:2|
1257446|Fiery Cord|254041|1|190|195|195|o|0|254042||4339:28,8343:4,249430:6,249409:4,7077:12|Spinning Wheel
1257445|Frothing Cord|254039|1|190|195|195|o|0|254040||4339:28,8343:4,249430:6,249409:4,7079:12|Spinning Wheel
1257444|Gilded Cord|254037|1|190|195|195|o|0|254038||4339:28,8343:4,249430:6,249409:4,3577:12|Spinning Wheel
1257448|Golden Cord|254045|1|190|195|195|o|0|254046||4339:28,8343:4,249430:6,249409:4,13926:12|Spinning Wheel
12075|Lavender Mageweave Shirt|10054|1|190|195|205|v|4000|10314|Borya@1454@H;Outfitter Eric@1455@A|4339:2,4342:2,8343:2|
12065|Mageweave Bag|10050|1|190|205|235|t|5000|0||4339:4,4291:2|
1257443|Mageweave Reagent Bag|254035|1|190|205|215|v|4750|254036|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:4,8343:2,249430:1,249409:1|
1257449|Radiant Cord|254047|1|190|195|195|o|0|254048||4339:28,8343:4,249430:6,249409:4,11178:12|Spinning Wheel
12066|Red Mageweave Gloves|10018|1|190|205|235|o|0|10312||4339:3,2604:2,8343:2|
12071|Shadoweave Gloves|10023|1|190|205|235|t|5400|0||4339:5,10285:5,8343:2|
12068|Stormcloth Vest|10020|1|190|205|235|o|0|254683||4339:5,7079:3,8343:2|
439091|Earthen Silk Belt|217248|1|195|215|245|o|0|217249||4305:5,7067:4,4234:4,7071:1,4291:2|
1257452|Netherflame Shoulders|254053|1|195|210|240|v|4875|254054|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:16,8343:3,249430:4,249409:3,7077:8,11175:2|Spinning Wheel
1257451|Netherfroth Shoulders|254051|1|195|210|240|v|4875|254052|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:16,8343:3,249430:4,249409:3,7079:8,11175:2|Spinning Wheel
1257450|Nethergeld Shoulders|254049|1|195|210|240|v|4875|254050|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:16,8343:3,249430:4,249409:3,3577:8,11175:2|Spinning Wheel
1257455|Netherlight Shoulders|254059|1|195|210|240|v|4875|254060|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:16,8343:3,249430:4,249409:3,11178:8,11175:2|Spinning Wheel
1257453|Netherpearl Shoulders|254055|1|195|210|240|v|4875|254056|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:16,8343:3,249430:4,249409:3,7971:8,11175:2|Spinning Wheel
1257454|Nethershine Shoulders|254057|1|195|210|240|v|4875|254058|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:16,8343:3,249430:4,249409:3,13926:8,11175:2|Spinning Wheel
12080|Pink Mageweave Shirt|10055|1|195|200|210|v|4000|10317|Borya@1454@H;Outfitter Eric@1455@A|4339:3,10290:1,8343:1|
12079|Red Mageweave Bag|10051|1|195|210|240|t|6500|0||4339:5,2604:2,8343:2|
12078|Red Mageweave Shoulders|10029|1|195|210|240|o|0|10315||4339:4,2604:2,8343:3|
12076|Shadoweave Shoulders|10028|1|195|210|240|t|5850|0||4339:5,10285:4,8343:2|
12077|Simple Black Dress|10053|1|195|200|210|t|5000|0||4339:3,2325:1,8343:1,2324:1|
12081|Admiral's Hat|10030|1|200|215|245|v|7000|10318|Cowardly Crosby@1434@A;Cowardly Crosby@1434@H|4339:3,4589:6,8343:2|
12088|Cindercloth Boots|10044|1|200|215|245|t|7500|0||4339:5,7077:1,8343:3,4304:2|
435827|Hyperconductive Arcano-Filament|213379|1|200|200|220|o|0|215368||4339:2,213378:5,8343:5|
12084|Red Mageweave Headband|10033|1|200|215|245|o|0|10320||4339:4,2604:2,8343:2|
12082|Shadoweave Boots|10031|1|200|215|245|t|6300|0||4339:6,10285:6,8343:3,4304:2|
12086|Shadoweave Mask|10025|1|200|215|245|o|0|10463||4339:2,10285:8,8343:2|
12083|Stormcloth Headband|10032|1|200|215|245|o|0|254684||4339:4,7079:4,8343:2|
12087|Stormcloth Shoulders|10038|1|200|215|245|o|0|254685||4339:5,7079:6,8343:3|
12085|Tuxedo Shirt|10034|1|200|205|215|v|4500|10321|Millie Gregorian@1458@H;Outfitter Eric@1455@A|4339:4,8343:2|
18401|Bolt of Runecloth|14048|1|205|210|215|t|10000|0||14047:5|
439085|Crimson Silk Robe|217245|1|205|220|250|o|0|217244||4305:8,7068:4,3827:2,2604:4,4291:1|
12092|Dreamweave Circlet|10041|1|205|220|250|t|7500|0||4339:8,8153:4,10286:2,8343:3,6037:1,1529:1|Spinning Wheel
26403|Festival Dress|21154|1|205|220|250|o|0|21722||14048:4,4625:2,2604:2,14341:1|
26407|Festival Suit|21542|1|205|220|250|o|0|21723||14048:4,4625:2,2604:2,14341:1|
1257458|Netherflame Cuffs|254065|1|205|220|250|v|5125|254066|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:18,8343:3,249430:6,249409:4,7077:10,11175:4|Spinning Wheel
1257457|Netherfroth Cuffs|254063|1|205|220|250|v|5125|254064|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:18,8343:3,249430:6,249409:4,7079:10,11175:4|Spinning Wheel
1257456|Nethergeld Cuffs|254061|1|205|220|250|v|5125|254062|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:18,8343:3,249430:6,249409:4,3577:10,11175:4|Spinning Wheel
1257461|Netherlight Cuffs|254071|1|205|220|250|v|5125|254072|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:18,8343:3,249430:6,249409:4,11178:10,11175:4|Spinning Wheel
1257459|Netherpearl Cuffs|254067|1|205|220|250|v|5125|254068|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:18,8343:3,249430:6,249409:4,7971:10,11175:4|Spinning Wheel
1257460|Nethershine Cuffs|254069|1|205|220|250|v|5125|254070|Jim'bek@1413@H;Mivin Shadowweave@1433@A|4339:18,8343:3,249430:6,249409:4,13926:10,11175:4|Spinning Wheel
12090|Stormcloth Boots|10039|1|205|220|250|o|0|254686||4339:6,7079:6,8343:3,4304:2|
18404|Frostweave Robe|13868|1|210|225|255|o|0|14467||14048:5,7079:2,14341:1|
18403|Frostweave Tunic|13869|1|210|225|255|o|0|14466||14048:5,7079:2,14341:1|
18402|Runecloth Belt|13856|1|210|225|255|t|10000|0||14048:3,14341:1|
1257469|Black Waistcord|254087|1|215|230|260|v|5375|254088|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:8,8343:4,249430:8,249409:5,7971:12|Spinning Wheel
18408|Cindercloth Vest|14042|1|215|230|260|o|0|14471||14048:5,7077:3,14341:1|
1257464|Earthenweave Cord|254077|1|215|230|260|o|0|254078||14048:4,7076:2,14341:1|
1257463|Earthenweave Gloves|254075|1|215|230|260|o|0|254076||14048:6,7076:1,14341:1|
1257468|Fiery Waistcord|254085|1|215|230|260|v|5375|254086|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:8,8343:4,249430:8,249409:5,7077:12|Spinning Wheel
18411|Frostweave Gloves|13870|1|215|230|260|o|0|14474||14048:3,7080:1,14341:1|
1257467|Frothing Waistcord|254083|1|215|230|260|v|5375|254084|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:8,8343:4,249430:8,249409:5,7079:12|Spinning Wheel
1257462|Ghostweave Cord|254073|1|215|230|260|o|0|254074||14048:4,9210:1,14227:1,14341:1|
1257466|Gilded Waistcord|254081|1|215|230|260|v|5375|254082|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:8,8343:4,249430:8,249409:5,3577:12|Spinning Wheel
1257470|Golden Waistcord|254089|1|215|230|260|v|5375|254090|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:8,8343:4,249430:8,249409:5,13926:12|Spinning Wheel
1257471|Radiant Waistcord|254091|1|215|230|260|v|5375|254092|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:8,8343:4,249430:8,249409:5,11178:12|Spinning Wheel
18405|Runecloth Bag|14046|1|215|230|260|v|12000|14468|Qia@1452@A;Qia@1452@H|14048:5,8170:2,14341:1,249430:4,249409:2|
1257465|Runecloth Reagent Bag|254079|1|215|230|260|v|5375|254080|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:5,8170:2,14341:1,249431:1|
18406|Runecloth Robe|13858|1|215|230|260|v|12000|14469|Darnall@1450@A;Darnall@1450@H|14048:5,14227:1,14341:1|
18407|Runecloth Tunic|13857|1|215|230|260|o|0|14470||14048:5,14227:1,14341:1|
26085|Soul Pouch|21340|1|215|230|260|v|12000|21358|Vizzklick@1446@A;Vizzklick@1446@H|14048:6,8170:4,7972:2,14341:1|
18410|Ghostweave Belt|14143|1|220|235|265|o|0|14473||14048:3,9210:2,14227:1,14341:1|
18409|Runecloth Cloak|13860|1|220|240|270|v|12000|14472|Darnall@1450@A;Darnall@1450@H|14048:4,14227:1,14341:1|
18415|Brightcloth Gloves|14101|1|225|240|270|o|0|14479||14048:4,3577:2,14341:1|
18414|Brightcloth Robe|14100|1|225|240|270|o|0|14478||14048:5,3577:2,14341:1|
18412|Cindercloth Gloves|14043|1|225|240|270|o|0|14476||14048:4,7077:3,14341:1|
1257472|Earthenweave Boots|254093|1|225|240|270|o|0|254094||14048:4,7076:2,8170:2,14341:1|
18413|Ghostweave Gloves|14142|1|225|240|270|o|0|14477||14048:4,9210:2,14227:1,14341:1|
18416|Ghostweave Vest|14141|1|225|240|270|o|0|14480||14048:6,9210:4,14227:1,14341:1|
18420|Brightcloth Cloak|14103|1|230|245|275|o|0|14484||14048:4,3577:2,14341:1|
27724|Cenarion Herb Bag|22251|1|230|245|275|v|20000|22310|Mishta@1451@A;Mishta@1451@H|14048:5,8831:10,11040:8,14341:2|
18418|Cindercloth Cloak|14044|1|230|245|275|o|0|14482||14048:5,7078:1,14341:1|
27659|Enchanted Runecloth Bag|22248|1|230|245|275|v|20000|22308|Kania@1451@A;Kania@1451@H|14048:5,16203:2,14341:2|
18419|Felcloth Pants|14107|1|230|245|275|v|16000|14483|Lorelae Wintersong@1450@A;Lorelae Wintersong@1450@H|14048:5,14256:4,14341:1|
18560|Mooncloth|14342|1|230|270|300|v|20000|14526|Qia@1452@A;Qia@1452@H|14256:2|Moonwell
18417|Runecloth Gloves|13863|1|230|245|275|v|16000|14481|Qia@1452@A;Qia@1452@H|14048:4,8170:4,14341:1|
18421|Wizardweave Leggings|14132|1|230|245|275|o|0|14485||14048:6,11176:1,14341:1|
1257476|Black Gloves|254101|1|235|240|240|o|0|254102||14048:8,8343:4,249430:4,249409:4,7971:4|Spinning Wheel
1257482|Black Sandals|254113|1|235|250|280|v|5875|254114|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:10,8343:4,249430:10,249409:6,7971:14,249427:4|Spinning Wheel
18434|Cindercloth Pants|14045|1|235|250|280|o|0|14490||14048:6,7078:1,14341:1|
18422|Cloak of Fire|14134|1|235|250|280|o|0|14486||14048:6,7078:4,7077:4,7068:4,14341:1|Spinning Wheel
1257475|Fiery Gloves|254099|1|235|240|240|o|0|254100||14048:8,8343:4,249430:4,249409:4,7077:4|Spinning Wheel
1257481|Fiery Sandals|254111|1|235|250|280|v|5875|254112|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:10,8343:4,249430:10,249409:6,7077:14,249427:4|Spinning Wheel
18424|Frostweave Pants|13871|1|235|250|280|o|0|14489||14048:6,7080:1,14341:1|
1257474|Frothing Gloves|254097|1|235|240|240|o|0|254098||14048:8,8343:4,249430:4,249409:4,7079:4|Spinning Wheel
1257480|Frothing Sandals|254109|1|235|250|280|v|5875|254110|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:10,8343:4,249430:10,249409:6,7079:14,249427:4|Spinning Wheel
1257473|Gilded Gloves|254095|1|235|240|240|o|0|254096||14048:8,8343:4,249430:4,249409:4,3577:4|Spinning Wheel
1257479|Gilded Sandals|254107|1|235|250|280|v|5875|254108|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:10,8343:4,249430:10,249409:6,3577:14,249427:4|Spinning Wheel
1257477|Golden Gloves|254103|1|235|240|240|o|0|254104||14048:8,8343:4,249430:4,249409:4,13926:4|Spinning Wheel
1257483|Golden Sandals|254115|1|235|250|280|v|5875|254116|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:10,8343:4,249430:10,249409:6,13926:14,249427:4|Spinning Wheel
1257478|Radiant Gloves|254105|1|235|240|240|o|0|254106||14048:8,8343:4,249430:4,249409:4,11178:4|Spinning Wheel
1257484|Radiant Sandals|254117|1|235|250|280|v|5875|254118|Jim'bek@1413@H;Mivin Shadowweave@1433@A|14048:10,8343:4,249430:10,249409:6,11178:14,249427:4|Spinning Wheel
18423|Runecloth Boots|13864|1|235|250|280|v|20000|14488|Darnall@1450@A;Darnall@1450@H|14048:4,14227:2,8170:4,14341:1|
1257485|Earthenweave Mantle|254119|1|240|255|285|o|0|254120||14048:6,7076:1,14341:1|
18437|Felcloth Boots|14108|1|240|255|285|o|0|14492||14048:6,14256:4,8170:4,14341:1|
18438|Runecloth Pants|13865|1|240|255|285|o|0|14491||14048:6,14227:2,14341:1|
18439|Brightcloth Pants|14104|1|245|260|290|o|0|14494||14048:6,3577:4,14227:1,14341:1|
1257488|Earthenweave Leggings|254125|1|245|260|290|o|0|254126||14048:6,7076:2,14341:1|
18442|Felcloth Hood|14111|1|245|260|290|o|0|14496||14048:5,14256:4,14341:1|
18441|Ghostweave Pants|14144|1|245|260|290|o|0|14495||14048:6,9210:4,14341:1|
18440|Mooncloth Leggings|14137|1|245|270|300|o|0|14497||14048:6,14342:4,14341:1|Spinning Wheel
18436|Robe of Winter Night|14136|1|245|260|290|o|0|14493||14048:10,14256:12,12808:4,7080:4,14341:1|Spinning Wheel
1227723|Crusader's Knapsack|239147|1|250|260|265|o|0|239149||12811:1,14048:14,2604:8,14227:3|
1257486|Earthenweave Vest|254121|1|250|265|295|o|0|254122||14048:8,7076:1,14341:1|
1257489|Ghostweave Mantle|254127|1|250|265|295|o|0|254128||14048:5,9210:3,14227:1,14341:1|
44950|Green Winter Clothes|34087|1|250|250|255|v|5000|34261||14048:4,2997:1,2605:2,14341:1|
44958|Red Winter Clothes|34085|1|250|250|255|v|5000|34319||14048:4,2997:1,2604:2,14341:1|
1257487|Runecloth Cuffs|254123|1|250|265|295|v|100000|254124|Pexmit@2482@A;Pexmit@2482@H|14048:5,14227:1,14341:1|
18444|Runecloth Headband|13866|1|250|265|295|o|0|14498||14048:4,14227:2,14341:1|
1224610|Scarlet Augur's Cuffs|238267|1|250|260|305|o|0|238301||14048:8|Crusader's Loom
1224612|Scarlet Augur's Strap|238269|1|250|260|305|o|0|238303||12811:1,14048:10|Crusader's Loom
23664|Argent Boots|19056|1|255|270|300|v|22000|19216|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|14048:6,12810:4,13926:2,12809:2,14227:2|Spinning Wheel
27660|Big Bag of Enchantment|22249|1|255|270|300|o|0|22309||14048:6,14344:4,12810:4,14227:4|
1257491|Earthenweave Cuffs|254131|1|255|270|300|o|0|254132||14048:5,7076:1,14341:1|
1257490|Ghostweave Boots|254129|1|255|265|295|o|0|254130||14048:4,9210:2,14227:1,8170:2,14341:1|
18445|Mooncloth Bag|14155|1|255|270|300|o|0|14499||14048:4,14342:1,14341:1,249431:10,249430:2,249409:4|
1257492|Mooncloth Reagent Bag|254133|1|255|270|300|o|0|254134||14048:4,14342:1,14341:1,249431:10,249430:1,249409:1|
27725|Satchel of Cenarius|22252|1|255|270|300|v|50000|22312|Mishta@1451@A;Mishta@1451@H|14048:6,14342:2,13468:1,14227:4|
23662|Wisdom of the Timbermaw|19047|1|255|270|300|v|22000|19215|Meilosh@1448@A;Meilosh@1448@H|14048:8,7076:3,12803:3,14227:2|Spinning Wheel
18446|Wizardweave Robe|14128|1|255|270|300|o|0|14500||14048:8,11176:2,14341:1|
1257494|Earthenweave Crown|254137|1|260|275|305|o|0|254138||14048:6,7076:3,14341:1|
18451|Felcloth Robe|14106|1|260|275|305|o|0|14506||14048:8,14256:8,12662:4,14341:2|
1257493|Ghostweave Hood|254135|1|260|275|305|o|0|254136||14048:6,9210:3,14227:2,14341:1|
18449|Runecloth Shoulders|13867|1|260|275|305|o|0|14504||14048:7,14227:2,8170:4,14341:1|
1224611|Scarlet Augur's Mitts|238268|1|260|270|305|o|0|238302||12811:1,14048:10|Crusader's Loom
1224614|Scarlet Augur's Soles|238271|1|260|270|305|o|0|238305||12811:1,14048:10|Crusader's Loom
18450|Wizardweave Turban|14130|1|260|275|305|o|0|14505||14048:6,11176:4,7910:1,14341:1|
18453|Felcloth Shoulders|14112|1|265|280|310|o|0|14508||14048:7,14256:6,12662:4,8170:4,14341:2|
18447|Mooncloth Vest|14138|1|270|285|315|o|0|14501||14048:6,14342:4,14341:1|Spinning Wheel
1224613|Scarlet Augur's Leggings|238270|1|270|280|305|o|0|238304||12938:1,12811:1,14048:12|Crusader's Loom
22902|Mooncloth Robe|18486|1|275|290|320|v|40000|18487||14048:6,14342:4,13926:2,14341:2|Spinning Wheel
18448|Mooncloth Shoulders|14139|1|275|290|320|o|0|14507||14048:5,14342:5,14341:1|Spinning Wheel
22870|Cloak of Warding|18413|1|280|295|325|o|0|18418||14048:12,12809:4,12360:1,14341:2|Spinning Wheel
22867|Felcloth Gloves|18407|1|280|295|325|o|0|18415||14048:12,14256:20,12662:6,12808:8,14341:2|Spinning Wheel
22868|Inferno Gloves|18408|1|280|295|325|o|0|18416||14048:12,7078:10,7910:2,14341:2|Spinning Wheel
18452|Mooncloth Circlet|14140|1|280|295|325|o|0|14509||14048:4,14342:6,12800:1,12810:2,14341:2|Spinning Wheel
22869|Mooncloth Gloves|18409|1|280|295|325|o|0|18417||14048:12,14342:6,13926:2,14341:2|Spinning Wheel
1224607|Scarlet Augur's Hood|238264|1|280|285|305|o|0|238298||12938:1,12811:2,14048:12|Crusader's Loom
1224608|Scarlet Augur's Mantle|238265|1|280|285|305|o|0|238299||12811:1,14048:10|Crusader's Loom
1224609|Scarlet Augur's Vestments|238266|1|280|285|305|o|0|238300||12938:1,12811:1,14048:12|Crusader's Loom
26086|Felcloth Bag|21341|1|285|260|290|o|0|21369||14256:12,12810:6,20520:2,14227:4|Spinning Wheel
22813|Gordok Ogre Suit|18258|1|285|285|295|t|0|0||14048:2,8170:4,18240:1,14341:1|
19435|Mooncloth Boots|15802|1|285|285|315|t|0|0||14048:6,14342:4,7971:2,14341:1|Spinning Wheel
24902|Runed Stygian Belt|20539|1|285|300|330|o|0|20548||14048:2,20520:6,14256:2,12810:2,14227:2|Loom
24903|Runed Stygian Boots|20537|1|285|300|330|o|0|20547||14048:4,20520:6,14256:4,12810:2,14227:2|Loom
24901|Runed Stygian Leggings|20538|1|285|300|330|o|0|20546||14048:6,20520:8,14256:6,14227:2|Loom
1297123|Swarmtender's Gloves|275607|1|285|290|295|v|75000|275583|Mishta@1451@A;Mishta@1451@H|14048:4,14343:1,7080:3,14341:6|Loom
1297120|Venomspew Gloves|275604|1|285|290|295|v|75000|275580|Mishta@1451@A;Mishta@1451@H|14048:4,14343:1,7082:3,14341:6|Loom
1227724|Crimson Dawnwoven Bag|239148|1|290|300|305|o|0|239150||12938:1,14048:24,2604:4,12808:2,12811:2|
461752|Incandescent Mooncloth Leggings|227864|1|290|305|335|o|0|228318||14048:6,14342:4,14341:1|
23663|Mantle of the Timbermaw|19050|1|290|305|334|v|40000|19218|Meilosh@1448@A;Meilosh@1448@H|14342:5,7076:5,12803:5,14227:2|Loom
1297124|Swarmtender's Cord|275608|1|290|295|300|v|75000|275584|Mishta@1451@A;Mishta@1451@H|14048:6,14343:1,7080:3,14341:6|Loom
1297121|Venomspew Cord|275605|1|290|295|300|v|75000|275581|Mishta@1451@A;Mishta@1451@H|14048:6,14343:1,7082:3,14341:6|Loom
22866|Belt of the Archmage|18405|1|295|310|340|o|0|18414||14048:16,9210:8,14342:8,7080:10,7078:10,14344:4,14341:6,249431:10|Loom
18454|Gloves of Spell Mastery|14146|1|295|310|340|o|0|14511||14048:10,14342:8,9210:8,13926:4,12364:4,12810:6,14341:2,249431:10|Loom
18457|Robe of the Archmage|14152|1|295|310|340|o|0|14513||14048:12,7078:8,7082:8,7076:8,7080:8,14341:2,249431:10|Loom
18458|Robe of the Void|14153|1|295|310|340|o|0|14514||14048:12,12662:20,14256:40,7078:8,12808:8,14341:2,249431:10|Loom
1297125|Swarmtender's Footpads|275609|1|295|295|300|v|75000|275585|Mishta@1451@A;Mishta@1451@H|14048:5,14343:1,7080:3,14341:6|Loom
18456|Truefaith Vestments|14154|1|295|310|340|o|0|14512||14048:12,14342:8,12811:2,13926:2,9210:8,14341:2,249431:10|Loom
1297122|Venomspew Footpads|275606|1|295|295|300|v|75000|275582|Mishta@1451@A;Mishta@1451@H|14048:5,14343:1,7082:3,14341:6|Loom
23665|Argent Shoulders|19059|1|300|305|335|v|40000|19217|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|14342:5,12809:2,14227:2|Loom
24093|Bloodvine Boots|19684|1|300|315|345|v|50000|19766|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|14342:3,19726:3,12810:4,14048:4,14227:4|
24092|Bloodvine Leggings|19683|1|300|315|345|v|50000|19765|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|14342:4,19726:4,12804:4,14048:4,14227:2|
24091|Bloodvine Vest|19682|1|300|315|345|v|50000|19764|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|14342:3,19726:5,12804:4,14048:4,14227:2|
1292964|Boots of Conviction|273927|1|300|320|330|o|0|273995||274030:3,14342:2,14048:16,14341:8|Loom
18455|Bottomless Bag|14156|1|300|315|345|o|0|14510||14048:8,14342:12,14344:2,249429:5,249428:5,249431:8,14341:2|Loom
463972|Bottomless Bag|228994|1|300|315|345|o|0|228993||14048:8,14342:12,14344:2,17012:2,14341:2|
1257495|Bottomless Reagent Bag|254139|1|300|315|345|o|0|254140||14048:8,14342:12,14344:2,249427:5,14341:2,249428:5,249429:5|Loom
1306544|Cloak of Earth and Sky|279270|1|300|310|325|o|0|279319||274030:1,14342:1,14048:5|Loom
26087|Core Felcloth Bag|21342|1|300|315|345|o|0|21371||14256:20,17012:16,19726:8,7078:4,14227:4|
1292980|Demonheart Boots|273943|1|300|320|330|o|0|274011||274030:3,14342:2,14048:16,14341:8|Loom
1292978|Demonheart Gloves|273941|1|300|320|330|o|0|274009||274030:3,14342:2,14048:16,14341:8|Loom
1292977|Demonheart Leggings|273940|1|300|320|330|o|0|274008||274030:5,14342:3,14048:22,14341:8|Loom
1292979|Demonheart Spaulders|273942|1|300|320|330|o|0|274010||274030:3,14342:2,14048:16,14341:8|Loom
462282|Embroidered Belt of the Archmage|228476|1|300|315|345|o|0|228477||14048:16,9210:10,14342:10,7080:12,7078:12,14344:6,14341:6|
1306543|Fel Cape|279269|1|300|310|325|o|0|279318||274030:1,14342:1,14048:5|Loom
1306545|Felblood Soul Bag|279271|1|300|310|325|o|0|279320||14256:8,14048:6|Loom
20849|Flarecore Gloves|16979|1|300|315|345|v|80000|17018||14048:8,17010:6,7078:4,12810:2,14341:2|Loom
23667|Flarecore Leggings|19165|1|300|315|345|v|90000|19220||14342:8,17010:5,17011:3,7078:10,14227:4|Loom
20848|Flarecore Mantle|16980|1|300|315|345|v|180000|17017||14048:12,17010:4,17011:4,12810:6,14341:2|
23666|Flarecore Robe|19156|1|300|315|345|v|60000|19219||14342:10,17010:2,17011:3,7078:6,14227:4|Loom
22759|Flarecore Wraps|18263|1|300|320|350|o|0|18265||14342:6,17010:8,7078:2,12810:6,14341:4|
28210|Gaea's Embrace|22660|1|300|315|345|v|90000|22683|Mishta@1451@A;Mishta@1451@H|19726:1,14342:2,12803:4,14227:4|
28208|Glacial Cloak|22658|1|300|315|345|t|0|0||22682:5,14048:4,7080:2,14227:4|
28205|Glacial Gloves|22654|1|300|315|345|t|0|22684||22682:5,14048:4,7080:4,14227:4|
28207|Glacial Vest|22652|1|300|315|345|t|0|22686||22682:7,14048:8,7080:6,14227:8|
28209|Glacial Wrists|22655|1|300|315|345|t|0|22687||22682:4,14048:2,7080:2,14227:4|
1292958|Gloves of Conviction|273921|1|300|320|330|o|0|273989||274030:3,14342:2,14048:16,14341:8|Loom
1292962|Handguards of Conviction|273925|1|300|320|330|o|0|273993||274030:3,14342:2,14048:16,14341:8|Loom
461750|Incandescent Mooncloth Circlet|227863|1|300|315|345|o|0|228317||14048:4,14342:6,12800:1,12810:2,14341:2|
461708|Incandescent Mooncloth Robe|227861|1|300|315|345|o|0|228303||14048:6,14342:4,13926:2,14341:2|
461747|Incandescent Mooncloth Vest|227860|1|300|315|345|o|0|228316||14048:6,14342:4,14341:1|
461727|Leather-Reinforced Runecloth Bag|227844|1|300|315|345|o|0|228121||14048:5,8170:2,14341:1,15407:1|
1292961|Leggings of Conviction|273924|1|300|320|330|o|0|273992||274030:5,14342:3,14048:22,14341:8|Loom
1263080|Loom|279959|1|300|300|300|o|0|273124||273131:1,14048:4,4470:4|
1306541|Mana-infused Cord|279267|1|300|310|325|o|0|279316||274030:2,14342:2,14048:7|Loom
1292944|Manaflare Boots|273907|1|300|320|330|o|0|273975||274030:3,14342:2,14048:16,14341:8|Loom
1292942|Manaflare Gloves|273905|1|300|320|330|o|0|273973||274030:3,14342:2,14048:16,14341:8|Loom
1292943|Manaflare Mantle|273906|1|300|320|330|o|0|273974||274030:3,14342:2,14048:16,14341:8|Loom
1292941|Manaflare Pants|273904|1|300|320|330|o|0|273972||274030:5,14342:3,14048:22,14341:8|Loom
1292959|Mantle of Conviction|273922|1|300|320|330|o|0|273990||274030:3,14342:2,14048:16,14341:8|Loom
1292957|Pants of Conviction|273920|1|300|320|330|o|0|273988||274030:5,14342:3,14048:22,14341:8|Loom
1292963|Pauldrons of Conviction|273926|1|300|320|330|o|0|273994||274030:3,14342:2,14048:16,14341:8|Loom
1306542|Rime-encrusted Boots|279268|1|300|310|325|o|0|279317||274030:2,14342:2,14048:7|Loom
1306540|Robes of Fiery Devastation|279266|1|300|310|325|o|0|279315||274030:3,14342:3,14048:9|Loom
28481|Sylvan Crown|22757|1|300|315|345|v|50000|22773|Mishta@1451@A;Mishta@1451@H|14048:4,14342:2,12803:2,14227:2|
28482|Sylvan Shoulders|22758|1|300|315|345|v|50000|22772|Mishta@1451@A;Mishta@1451@H|14048:2,12803:4,14227:2|
28480|Sylvan Vest|22756|1|300|315|345|v|50000|22774|Mishta@1451@A;Mishta@1451@H|14048:4,19726:2,12803:2,14227:2|
1292960|Treads of Conviction|273923|1|300|320|330|o|0|273991||274030:3,14342:2,14048:16,14341:8|Loom
]==]
R[202] = [==[
1213573|Arcane Megabomb|233984|5||315|330|o|0|0||16006:1,20725:1,14047:1|
12719|Explosive Arrow|10579|100||210|250|o|0|0||3030:100,10505:2,3860:2|Arclight Spanner, Gyromatic Micro-Adjustor
461710|Fiery Core Sharpshooter Rifle|227849|1||320|340|o|0|0||17010:4,17011:2,12360:6,16006:2,16000:2|Blacksmith Hammer, Arclight Spanner, Anvil
12904|Gnomish Ham Radio|10723|1||240|260|o|0|0||10561:1,3860:2,4389:1,10560:1|Blacksmith Hammer, Arclight Spanner, Anvil
12720|Goblin "Boom" Box|10580|1||235|255|o|0|0||10561:1,10505:2,10558:1,3860:2|Blacksmith Hammer, Arclight Spanner, Anvil
12722|Goblin Radio|10585|1||240|260|o|0|0||10561:1,3860:2,4389:1,10560:1|Blacksmith Hammer, Arclight Spanner, Anvil
12900|Mobile Alarm|10719|1||205|245|o|0|0||10559:1,10560:1,3860:4|Blacksmith Hammer, Arclight Spanner, Anvil
1213646|Obsidian Blasting Powder|234005|1||315|330|o|0|0||22202:2|
3920|Crafted Light Shot|8067|200|1|30|60|a|0|0||4357:1,2840:1|
3918|Rough Blasting Powder|4357|1|1|20|40|a|0|0||2835:1|
3919|Rough Dynamite|4358|2|1|30|60|a|0|0||4357:1,2589:1|
1230656|Reagent Bot|279950|1|20|20|20|t|100|0||4359:1,4361:1|
1266905|SAF-T Dynamite|260792|1|25|25|35|v|625|264202|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4357:2,2589:1|
1266893|SAF-T Tabs|260784|1|25|25|30|v|625|264201|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|2589:1,249409:1|
3922|Handful of Copper Bolts|4359|1|30|45|60|t|115|0||2840:1|Blacksmith Hammer, Anvil
3923|Rough Copper Bomb|4360|2|30|60|90|t|130|0||2840:1,4359:1,4357:2,2589:1|Blacksmith Hammer, Anvil
7430|Arclight Spanner|6219|1|50|70|90|t|150|0||2840:6|Blacksmith Hammer, Anvil
3924|Copper Tube|4361|1|50|80|110|t|150|0||2840:2,2880:1|Blacksmith Hammer, Anvil
3925|Rough Boomstick|4362|1|50|80|110|t|150|0||4361:1,4359:1,4399:1|Blacksmith Hammer, Anvil
1266906|SAF-T Copper Bomb|260793|1|55|55|65|v|1375|264203|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|2840:1,4359:1,4357:2,2589:1,260784:2|Blacksmith Hammer, Anvil
3977|Crude Scope|4405|1|60|90|120|t|200|0||4361:1,774:1,4359:1|Arclight Spanner
3926|Copper Modulator|4363|1|65|95|125|t|225|0||4359:2,2840:1,2589:2|Blacksmith Hammer, Arclight Spanner, Anvil
1302161|Harvester Override Signalcaster|277132|1|65|65|80|o|0|277470||255007:4,4363:2,4405:1|Blacksmith Hammer, Arclight Spanner
3929|Coarse Blasting Powder|4364|1|75|85|95|t|250|0||2836:1|
3931|Coarse Dynamite|4365|2|75|90|105|t|250|0||4364:3,2589:1|
3930|Crafted Heavy Shot|8068|200|75|85|95|t|250|0||4364:1,2840:1|
3928|Mechanical Squirrel|4401|1|75|105|135|o|0|4408||4363:1,4359:1,2840:1,774:2|Blacksmith Hammer, Arclight Spanner, Anvil
1317958|Satchel of Copper Bombs|285275|1|85|90|95|v|5000|285285|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4360:20,2318:6,4359:4|Anvil
3932|Target Dummy|4366|1|85|115|145|t|300|0||4363:1,4359:2,2841:1,2592:1|Blacksmith Hammer, Arclight Spanner, Anvil
3973|Silver Contact|4404|5|90|110|140|t|300|0||2842:1|
8339|EZ-Thro Dynamite|6714|2|100|115|130|o|0|6716||4364:3,2589:1,260794:1|
1266907|EZ-Thro Wrap|260794|1|100|100|105|v|2500|264204|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|2592:1,249410:1|
3934|Flying Tiger Goggles|4368|1|100|130|160|t|400|0||2318:6,818:2|Arclight Spanner
8334|Practice Lock|6712|1|100|115|130|t|300|0||2841:1,4359:2,2880:1|Blacksmith Hammer, Anvil
3933|Small Seaforium Charge|4367|1|100|130|160|o|0|4409||4364:2,4363:1,2318:1,159:1|
3938|Bronze Tube|4371|1|105|105|155|t|450|0||2841:2,2880:1|Blacksmith Hammer, Anvil
3936|Deadly Blunderbuss|4369|1|105|130|155|t|420|0||4361:2,4359:4,4399:1,2319:2|Blacksmith Hammer, Arclight Spanner, Anvil
3937|Large Copper Bomb|4370|3|105|105|155|t|450|0||2840:3,4364:4,4404:1|Blacksmith Hammer, Anvil
3978|Standard Scope|4406|1|110|135|160|t|475|0||4371:1,1206:1|Arclight Spanner
3939|Lovingly Crafted Boomstick|4372|1|120|145|170|v|1000|13309|Fradd Swiftgear@1437@A;Jinky Twizzlefixxit@1441@H|4371:2,4359:2,4400:1,1206:3|Blacksmith Hammer, Arclight Spanner, Anvil
1249634|Sandpaper|249432|1|120|130|155|t|500|0||249425:2,2996:1|
3940|Shadow Goggles|4373|1|120|145|170|o|0|4410||2319:4,1210:2|
3941|Small Bronze Bomb|4374|2|120|120|170|t|500|0||4364:4,2841:2,4404:1,2592:1|Blacksmith Hammer, Anvil
1293088|9-60 Battery Pack|274048|1|125|125|145|o|0|274049||249409:1,249391:1,3575:1|Arclight Spanner, Gyromatic Micro-Adjustor, Anvil
3947|Crafted Solid Shot|8069|200|125|125|145|t|300|0||4377:1,2841:1|
3944|Flame Deflector|4376|1|125|125|175|o|0|4411||4375:1,4402:1|Blacksmith Hammer, Arclight Spanner, Anvil
9269|Gnomish Universal Remote|7506|1|125|150|175|v|1200|7560|Gearcutter Cogspinner@1455@A;Jinky Twizzlefixxit@1441@H|2841:6,4375:1,814:2,818:1,774:1|Blacksmith Hammer, Arclight Spanner, Anvil
3945|Heavy Blasting Powder|4377|1|125|125|145|t|500|0||2838:1|
3946|Heavy Dynamite|4378|3|125|125|145|t|500|0||4377:2,2592:1|
26416|Small Blue Rocket|21558|5|125|125|150|o|0|21724||4364:1,2319:1|
26417|Small Green Rocket|21559|5|125|125|150|o|0|21725||4364:1,2319:1|
1319154|Small Purple Rocket|21560|5|125|125|150|o|0|286076||4364:1,2319:1|
26418|Small Red Rocket|21557|5|125|125|150|o|0|21726||4364:1,2319:1|
1319155|Small White Rocket|21561|5|125|125|150|o|0|286077||4364:1,2319:1|
1319156|Small Yellow Rocket|21562|5|125|125|150|o|0|286078||4364:1,2319:1|
3942|Whirring Bronze Gizmo|4375|1|125|125|175|t|500|0||2841:2,2592:1|Blacksmith Hammer, Arclight Spanner, Anvil
1266908|EZ-Thro Copper Bomb XL|260795|1|130|130|180|v|3250|264205|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|2840:3,4364:4,4404:1,260794:1|Blacksmith Hammer, Anvil
3949|Silver-plated Shotgun|4379|1|130|155|180|t|550|0||4371:2,4375:2,4400:1,2842:3|Anvil
6458|Ornate Spyglass|5507|1|135|160|185|t|400|0||4371:2,4375:2,4363:1,1206:1|
424641|Shredder Autosalvage Unit|210147|1|135|135|145|o|0|210178||4382:1,4375:2,4234:1|Blacksmith Hammer, Arclight Spanner, Anvil
3950|Big Bronze Bomb|4380|3|140|140|190|t|600|0||4377:2,2841:3,4404:1|Blacksmith Hammer, Arclight Spanner, Anvil
1286796|Hoof-Shaped Foot Pedal|269902|1|140|150|160|v|3000|269903|Gorhak@1443@A;Gorhak@1443@H|4387:3,4382:2,4389:1,10558:1,4234:4|Arclight Spanner, Gyromatic Micro-Adjustor
3952|Minor Recombobulator|4381|1|140|165|190|v|1500|14639|Fradd Swiftgear@1437@A;Gagsprocket@1413@H|4371:1,4375:2,2319:2,1206:1|
1263034|Repair Bot|279949|1|140|140|140|o|0|273092||4375:2,4371:1,4234:1|Arclight Spanner
3953|Bronze Framework|4382|1|145|145|195|t|600|0||2841:2,2319:1,2592:1|
3954|Moonsight Rifle|4383|1|145|170|195|o|0|4412||4371:3,4375:3,4400:1,1705:2|Blacksmith Hammer, Arclight Spanner, Anvil
1266909|No Slip SAF-T Padding|260796|1|145|145|150|v|3625|264206|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4234:1,249430:1|
1266910|SAF-T Bronze Bomb|260797|1|145|145|195|o|0|264207||4364:4,2841:2,4404:1,2592:1,260796:1|Blacksmith Hammer, Anvil
9271|Aquadynamic Fish Attractor|6533|3|150|150|170|t|500|0||2841:2,6530:1,4364:1|
23067|Blue Firework|9312|3|150|150|175|v|1800|18649|Darian Singh@1453@A|4377:1,4234:1|
3955|Explosive Sheep|4384|1|150|175|200|t|750|0||4382:1,4375:1,4377:2,2592:2|Blacksmith Hammer, Arclight Spanner, Anvil
12584|Gold Power Core|10558|3|150|150|190|t|1000|0||3577:1|Blacksmith Hammer, Arclight Spanner, Anvil
23068|Green Firework|9313|3|150|150|175|v|1800|18648|Crazk Sparks@1434@A;Crazk Sparks@1434@H|4377:1,4234:1|
3956|Green Tinted Goggles|4385|1|150|175|200|t|750|0||2319:4,1206:2,4368:1|Arclight Spanner
23066|Red Firework|9318|3|150|150|175|v|1800|18647|Sovik@1454@H|4377:1,4234:1|
1266911|SAF-T Jumbo Dynamite|260798|1|150|150|170|o|0|264208||4377:2,2592:1,260796:1|
3957|Ice Deflector|4386|1|155|175|195|v|1800|13308|Rizz Loosebolt@1416@A;Rizz Loosebolt@1416@H|4375:1,3829:1|Blacksmith Hammer, Arclight Spanner, Anvil
3959|Discombobulator Ray|4388|1|160|180|200|o|0|4413||4375:3,4306:2,1529:1,4371:1|Blacksmith Hammer, Arclight Spanner, Anvil
3958|Iron Strut|4387|1|160|160|180|t|800|0||3575:2|Blacksmith Hammer, Anvil
9273|Goblin Jumper Cables|7148|1|165|160|200|v|2000|7561|Kzixx@1431@A;Kzixx@1431@H|3575:6,4375:2,814:2,4306:2,1210:2,7191:1|
3960|Portable Bronze Mortar|4403|1|165|185|205|o|0|4414||4371:4,4387:1,4377:4,2319:4|Blacksmith Hammer, Arclight Spanner, Anvil
1317959|Satchel of Bronze Bombs|285276|1|165|170|175|v|5000|285286|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4380:20,2319:6,4375:1|Anvil
3961|Gyrochronatom|4389|1|170|170|210|t|900|0||3575:1,10558:1|Blacksmith Hammer, Arclight Spanner, Anvil
12587|Bright-Eye Goggles|10499|1|175|195|215|o|0|10601||4234:6,3864:2|Arclight Spanner, Gyromatic Micro-Adjustor
1308180|Clanking Cord|280308|1|175|180|185|v|4375|280323|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4371:2,4363:1,2319:4|Arclight Spanner, Gyromatic Micro-Adjustor, Anarchist's Workbench
3963|Compact Harvest Reaper Kit|4391|1|175|175|215|t|1000|0||4387:2,4382:1,4389:2,4234:4|Blacksmith Hammer, Arclight Spanner, Anvil
1308179|Gizmo Girdle|280307|1|175|180|185|v|4375|280322|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4375:2,4382:1,2319:4|Arclight Spanner, Gyromatic Micro-Adjustor, Anarchist's Workbench
12590|Gyromatic Micro-Adjustor|10498|1|175|175|215|t|1000|0||3859:4|Blacksmith Hammer, Anvil
3962|Iron Grenade|4390|3|175|175|215|t|1000|0||3575:1,4377:1,4306:1|Blacksmith Hammer, Anvil
26420|Large Blue Rocket|21589|5|175|175|200|o|0|21727||4377:1,4234:1|
26421|Large Green Rocket|21590|5|175|175|200|o|0|21728||4377:1,4234:1|
1319157|Large Purple Rocket|21591|5|175|175|200|o|0|286079||4377:1,4234:1|
26422|Large Red Rocket|21592|5|175|175|200|o|0|21729||4377:1,4234:1|
1319158|Large White Rocket|21593|5|175|175|200|o|0|286080||4377:1,4234:1|
1319159|Large Yellow Rocket|21595|5|175|175|200|o|0|286081||4377:1,4234:1|
1266912|SAF-T Bell|260799|1|175|175|180|v|4375|264209|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|2841:2,249432:1|Blacksmith Hammer, Anvil
1308182|Serrated Strap|280309|1|175|180|185|o|0|280324||4363:2,4371:1,3575:1|Arclight Spanner, Gyromatic Micro-Adjustor, Anarchist's Workbench
1266913|Shafety Sheep|260800|1|175|200|225|o|0|264210||4382:1,4375:1,4377:2,2592:2,260799:1|Blacksmith Hammer, Arclight Spanner, Anvil
12585|Solid Blasting Powder|10505|1|175|175|195|t|1000|0||7912:2|
12586|Solid Dynamite|10507|2|175|175|195|t|1000|0||10505:1,4306:1|
1308178|Whimsical Waistwrap|280306|1|175|180|185|v|4375|280321|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4382:2,4375:1,4305:2|Arclight Spanner, Gyromatic Micro-Adjustor, Anarchist's Workbench
3979|Accurate Scope|4407|1|180|200|220|v|2000|13310|Mazk Snipeshot@1434@A;Mazk Snipeshot@1434@H|4371:1,1529:1,3864:1|Arclight Spanner, Gyromatic Micro-Adjustor
3965|Advanced Target Dummy|4392|1|185|185|225|t|1200|0||4387:1,4382:1,4389:1,4234:4|Blacksmith Hammer, Arclight Spanner, Anvil
3966|Craftsman's Monocle|4393|1|185|205|225|o|0|4415||4234:6,3864:2|Arclight Spanner, Gyromatic Micro-Adjustor
8243|Flash Bomb|4852|1|185|185|225|o|0|6672||4611:1,4377:1,4306:1|
3967|Big Iron Bomb|4394|2|190|190|230|t|1400|0||3575:3,4377:3,4404:1|Blacksmith Hammer, Arclight Spanner, Anvil
1286792|Centaur Banner Deployment Device|269900|1|190|190|205|v|3000|269901|Gorhak@1443@A;Gorhak@1443@H|4387:6,4389:2,10558:4,4234:30|Arclight Spanner, Gyromatic Micro-Adjustor, Anvil
1266915|EZ-Thro Bronze Mortar|260802|1|190|210|230|o|0|264212||4371:4,4387:1,4377:4,2319:4,260801:1|Blacksmith Hammer, Arclight Spanner, Anvil
1266914|EZ-Thro Fireproof Fuse|260801|1|190|190|195|v|4750|264211|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4404:1,249428:1|Blacksmith Hammer, Arclight Spanner, Anvil
21940|Snowmaster 9000|17716|1|190|190|230|o|0|17720||3860:8,4389:4,17202:4,3829:1|Blacksmith Hammer, Arclight Spanner, Anvil
3968|Goblin Land Mine|4395|1|195|215|235|o|0|4416||4377:3,3575:2,4389:1|Blacksmith Hammer, Arclight Spanner, Anvil
12589|Mithril Tube|10559|1|195|195|235|t|1300|0||3860:3|Blacksmith Hammer, Anvil
1308184|Bent Goggles|280311|1|200|205|210|v|5000|280326|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|5507:1,4389:1,4234:8|Arclight Spanner, Gyromatic Micro-Adjustor, Anarchist's Workbench
1308186|Dented Goggles|280313|1|200|205|210|v|5000|280328|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|5507:1,4389:1,3860:2|Arclight Spanner, Gyromatic Micro-Adjustor, Anarchist's Workbench
23069|EZ-Thro Dynamite II|18588|1|200|200|220|v|5000|18650|Blizrik Buckshot@1446@A;Blizrik Buckshot@1446@H|10505:1,4306:1,260801:1|
1266916|EZ-Thro Grenade|260803|1|200|200|240|o|0|264213||3575:1,4377:1,4306:1,260801:1|Blacksmith Hammer, Arclight Spanner, Anvil
1308183|Floppy Goggles|280310|1|200|205|210|v|5000|280325|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|5507:1,4389:1,4339:4|Arclight Spanner, Gyromatic Micro-Adjustor, Anarchist's Workbench
3971|Gnomish Cloaking Device|4397|1|200|220|240|v|2400|7742|Zan Shivsproket@1416@A;Zan Shivsproket@1416@H|4389:4,1529:2,1705:2,3864:2,7191:1|Blacksmith Hammer, Arclight Spanner, Anvil
3972|Large Seaforium Charge|4398|1|200|200|240|o|0|4417||10505:2,4234:2,159:1|
3969|Mechanical Dragonling|4396|1|200|220|240|v|10000|13311|Gnaz Blunderflame@1434@A;Gnaz Blunderflame@1434@H|4382:1,4387:4,4389:4,3864:2,7191:1|Blacksmith Hammer, Arclight Spanner, Anvil
15255|Mechanical Repair Kit|11590|1|200|200|240|t|1500|0||3860:1,4338:1,10505:1|Blacksmith Hammer, Arclight Spanner, Anvil
435956|Polished Truesilver Gears|213383|1|200|200|220|o|0|215429||6037:1,213381:5|Blacksmith Hammer, Anvil
1308185|Stuckbutton Goggles|280312|1|200|205|210|v|5000|280327|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|5507:1,4389:1,4234:8|Arclight Spanner, Gyromatic Micro-Adjustor, Anarchist's Workbench
12591|Unstable Trigger|10560|1|200|200|240|t|1500|0||3860:1,4338:1,10505:1|Blacksmith Hammer, Arclight Spanner, Anvil
12594|Fire Goggles|10500|1|205|225|245|t|1600|0||4385:1,3864:2,7068:2,4234:4|Arclight Spanner, Gyromatic Micro-Adjustor
12899|Gnomish Shrink Ray|10716|1|205|225|245|t|1500|221327||10559:1,10560:1,3860:4,8151:4,1529:2|Blacksmith Hammer, Arclight Spanner, Anvil
12718|Goblin Construction Helmet|10543|1|205|225|245|t|1500|221335||3860:8,3864:1,7068:4|Blacksmith Hammer, Arclight Spanner, Anvil
12717|Goblin Mining Helmet|10542|1|205|225|245|t|1500|221336||3860:8,3864:1,7067:4|Blacksmith Hammer, Arclight Spanner, Anvil
12716|Goblin Mortar|10577|1|205|225|245|t|0|0||10559:2,3860:4,10505:5,10558:1,7068:1|Blacksmith Hammer, Arclight Spanner, Anvil
12715|Goblin Rocket Fuel Recipe|10644|1|205|205|205|t|1000|0||10648:1,10647:1|
12760|Goblin Sapper Charge|10646|1|205|205|245|t|1500|221338||4338:1,10505:3,10560:1|
12895|Inlaid Mithril Cylinder Plans|10713|1|205|205|205|t|1500|0||10648:1,10647:1|
15633|Lil' Smoky|11826|1|205|205|205|o|0|11827||7075:1,4389:2,7191:1,3860:2,6037:1|Blacksmith Hammer, Arclight Spanner, Anvil
12595|Mithril Blunderbuss|10508|1|205|225|245|t|1600|0||10559:1,10560:1,4400:1,3860:4,7068:2|Blacksmith Hammer, Arclight Spanner, Anvil
15628|Pet Bombling|11825|1|205|205|210|o|0|11828||4394:1,7077:1,7191:1,3860:6|Blacksmith Hammer, Arclight Spanner, Anvil
431362|Soul Vessel|211427|1|205|205|215|o|0|212230||1210:4,9262:1,16583:1|Arclight Spanner, Forge
12597|Deadly Scope|10546|1|210|230|250|v|3000|10602|Knaz Blunderflame@1434@A;Knaz Blunderflame@1434@H|10559:1,7909:2,4304:2|Blacksmith Hammer, Arclight Spanner, Anvil
12897|Gnomish Goggles|10545|1|210|230|250|t|1500|221328||10500:1,10559:1,10558:2,8151:2,4234:2|Arclight Spanner, Gyromatic Micro-Adjustor
12902|Gnomish Net-o-Matic Projector|10720|1|210|230|250|t|1800|221329||10559:1,10285:2,4337:4,10505:2,3860:4|Blacksmith Hammer, Arclight Spanner, Anvil
12596|Hi-Impact Mithril Slugs|10512|200|210|210|250|t|1700|0||3860:1,10505:1|Blacksmith Hammer, Anvil
12903|Gnomish Harm Prevention Belt|10721|1|215|235|255|t|2000|221330||7387:1,3860:4,6037:2,10560:1,7909:2|Blacksmith Hammer, Arclight Spanner, Anvil
12599|Mithril Casing|10561|1|215|215|255|t|1800|0||3860:3|Blacksmith Hammer, Arclight Spanner, Anvil
12603|Mithril Frag Bomb|10514|3|215|215|255|t|1800|0||10561:1,10560:1,10505:1|Blacksmith Hammer, Arclight Spanner, Anvil
1266918|SAF-T Bomb|260805|1|215|215|245|o|0|264215||3575:3,4377:3,4404:1,260804:1|Blacksmith Hammer, Arclight Spanner, Anvil
1266917|SAF-T Casing|260804|1|215|215|220|o|0|264214||10561:1,4234:1|Blacksmith Hammer, Anvil
12607|Catseye Ultra Goggles|10501|1|220|240|260|o|0|10603||4304:4,7909:2,10592:1|Arclight Spanner, Gyromatic Micro-Adjustor
12614|Mithril Heavy-bore Rifle|10510|1|220|240|260|o|0|10604||10559:2,10560:1,4400:1,3860:6,3864:2|Blacksmith Hammer, Arclight Spanner, Anvil
26423|Blue Rocket Cluster|21571|5|225|225|250|o|0|21730||10505:1,4304:1|
1266920|Compact Critter Carrier|260807|1|225|230|235|v|5625|264217|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4234:10,10559:10,11175:2,10558:1|Blacksmith Hammer, Arclight Spanner, Anvil
1266919|Emergency Field Cloak|260806|1|225|245|265|v|5625|264216|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4397:1,260804:1|Blacksmith Hammer, Arclight Spanner, Anvil
435966|Ez-Thro Radiation Bomb|215168|3|225|225|235|o|0|215432||10505:2,215430:1,3860:2|Blacksmith Hammer, Anvil
26442|Firework Launcher|21569|1|225|245|265|o|0|21738||9060:2,9061:2,10560:2,10561:1|
12905|Gnomish Rocket Boots|10724|1|225|245|265|t|2200|221331||10026:1,10559:2,4234:4,10505:8,4389:4|Blacksmith Hammer, Arclight Spanner, Anvil
8895|Goblin Rocket Boots|7189|1|225|245|265|t|2200|7192||10026:1,10559:2,4234:4,9061:2,10560:1|Blacksmith Hammer, Arclight Spanner, Anvil
26424|Green Rocket Cluster|21574|5|225|225|250|o|0|21731||10505:1,4304:1|
435964|High-Yield Radiation Bomb|215127|3|225|225|235|o|0|215431||10505:1,215430:1,3860:2|Blacksmith Hammer, Anvil
435960|Hyperconductive Goldwap|215115|1|225|225|235|o|0|215156||213383:3,213379:3,213369:1,3577:10|Arclight Spanner
12616|Parachute Cloak|10518|1|225|245|265|o|0|10606||4339:4,10285:2,10560:1,10505:4|Arclight Spanner, Gyromatic Micro-Adjustor
1319160|Purple Rocket Cluster|21575|5|225|225|250|o|0|286082||10505:1,4304:1|
26425|Red Rocket Cluster|21576|5|225|225|250|o|0|21732||10505:1,4304:1|
12615|Spellpower Goggles Xtreme|10502|1|225|245|265|o|0|10605||4304:4,7910:2|Arclight Spanner, Gyromatic Micro-Adjustor
435958|Whirling Truesilver Gearwall|213390|1|225|225|240|o|0|215153||213376:3,213383:5,213369:2,10561:2,4389:2,3860:15|Blacksmith Hammer, Anvil
1319161|White Rocket Cluster|21577|5|225|225|250|o|0|286083||10505:1,4304:1|
1319162|Yellow Rocket Cluster|21578|5|225|225|250|o|0|286084||10505:1,4304:1|
12617|Deepdive Helmet|10506|1|230|250|270|v|3600|10607|Jubie Gadgetspring@1447@A;Jubie Gadgetspring@1447@H|3860:8,10561:1,6037:1,818:4,774:4|Blacksmith Hammer, Arclight Spanner, Anvil
12906|Gnomish Battle Chicken|10725|1|230|250|270|t|2400|221332||10561:1,6037:6,3860:6,9060:2,10558:1,1529:2|Blacksmith Hammer, Arclight Spanner, Anvil
12755|Goblin Bomb Dispenser|10587|1|230|230|270|t|2400|221340||10561:2,10505:4,6037:6,10560:1,4407:2|Blacksmith Hammer, Arclight Spanner, Anvil
12618|Rose Colored Goggles|10503|1|230|250|270|t|2200|0||4304:6,7910:2|Arclight Spanner, Gyromatic Micro-Adjustor
1317960|Satchel of Iron Bombs|285277|1|230|235|240|v|5000|285287|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|4394:20,4304:6,4389:1|Anvil
12907|Gnomish Mind Control Cap|10726|1|235|255|275|t|2600|221333||3860:10,6037:4,10558:1,7910:2,4338:4|Blacksmith Hammer, Arclight Spanner, Anvil
12619|Hi-Explosive Bomb|10562|4|235|235|275|t|2400|0||10561:2,10560:1,10505:2|Blacksmith Hammer, Arclight Spanner, Anvil
12754|The Big One|10586|2|235|235|275|t|2600|221341||10561:1,9061:1,10507:6,10560:1|Blacksmith Hammer, Arclight Spanner, Anvil
1266921|EZ-Thro Tru-Trigger|260808|1|240|240|245|o|0|264218||6037:1,249431:1|Blacksmith Hammer, Arclight Spanner, Anvil
12759|Gnomish Death Ray|10645|1|240|260|280|t|2800|221334||10559:2,10560:1,12808:1,7972:4,9060:1|Blacksmith Hammer, Arclight Spanner, Anvil
12908|Goblin Dragon Gun|10727|1|240|260|280|t|2800|221342||10559:2,9061:4,3860:6,6037:6,10560:1|Blacksmith Hammer, Arclight Spanner, Anvil
12620|Sniper Scope|10548|1|240|260|280|o|0|10608||10559:1,7910:1,6037:2|Blacksmith Hammer, Arclight Spanner, Anvil
1266922|Tru-Trigger Frag Bomb|260809|1|240|240|280|o|0|264219||10561:1,10560:1,10505:1,260808:1|
12758|Goblin Rocket Helmet|10588|1|245|265|285|t|3000|221343||10543:1,9061:4,3860:4,10560:1|Blacksmith Hammer, Arclight Spanner, Anvil
12622|Green Lens|10504|1|245|265|285|t|2800|0||4304:8,1529:3,7909:3,10286:2,8153:2|Arclight Spanner, Gyromatic Micro-Adjustor
12621|Mithril Gyro-Shot|10513|200|245|245|285|t|2800|0||3860:2,10505:2|Blacksmith Hammer, Anvil
1221012|Creepy Censor Sensors|236871|1|250|275|280|o|0|236872||8170:8,12800:2|Arclight Spanner
19788|Dense Blasting Powder|15992|1|250|250|260|t|4000|0||12365:2|
23070|Dense Dynamite|18641|2|250|250|270|t|5000|0||15992:2,14047:3|
1266924|Gnomish Army Knife|260811|1|250|250|255|v|6250|264221|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|10561:1,10558:1,15994:2|Blacksmith Hammer, Arclight Spanner, Anvil
12624|Mithril Mechanical Dragonling|10576|1|250|270|290|v|4000|10609|Ruppo Zipcoil@1425@A;Ruppo Zipcoil@1425@H|3860:14,7077:4,6037:4,9060:2,9061:2,7910:2|Blacksmith Hammer, Arclight Spanner, Anvil
1228088|Pop-Up Shrub|237023|1|250|255|260|o|0|239222||15994:1,10560:1,4382:1|Arclight Spanner, Gyromatic Micro-Adjustor
1266923|SAF-T Disposable Parachute|260810|1|250|270|290|v|6250|264220|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|10518:1,260804:1|Arclight Spanner, Gyromatic Micro-Adjustor
19567|Salt Shaker|15846|1|250|270|290|t|4000|0||10561:1,12359:6,10558:1,10560:4|Blacksmith Hammer, Anvil
23507|Snake Burst Firework|19026|4|250|250|270|v|5000|19027|Zorbin Fandazzle@1444@A;Zorbin Fandazzle@1444@H|15992:2,14047:2,8150:1|
1226206|Tinkerbox|238737|1|250|260|280|o|0|0||10561:1,10558:2|Arclight Spanner, Gyromatic Micro-Adjustor
26011|Tranquil Mechanical Yeti|21277|1|250|320|340|t|0|0||15407:1,15994:4,7079:2,18631:2,10558:1|Blacksmith Hammer, Arclight Spanner, Anvil
23077|Gyrofreeze Ice Reflector|18634|1|260|280|300|v|12000|18652|Xizzer Fizzbolt@1452@A;Xizzer Fizzbolt@1452@H|15994:6,18631:2,12361:2,7078:4,3829:2,13467:4|Blacksmith Hammer, Arclight Spanner, Anvil
19790|Thorium Grenade|15993|3|260|280|300|v|12000|16041|Sovik@1454@H;Gearcutter Cogspinner@1455@A|15994:1,12359:3,15992:3,14047:3|Blacksmith Hammer, Anvil
19792|Thorium Rifle|15995|1|260|280|300|o|0|16043||10559:2,10561:2,15994:2,12359:4,10546:1|Blacksmith Hammer, Arclight Spanner, Anvil
19791|Thorium Widget|15994|1|260|280|300|v|12000|16042|Sovik@1454@H;Gearcutter Cogspinner@1455@A|12359:3,14047:1|Blacksmith Hammer, Arclight Spanner, Anvil
23071|Truesilver Transformer|18631|1|260|270|280|v|12000|18651|Mazk Snipeshot@1434@A;Mazk Snipeshot@1434@H|6037:2,7067:2,7069:1|Blacksmith Hammer, Arclight Spanner, Anvil
1317270|Unsanctified Grenade|284869|3|260|280|300|o|0|284870||18631:1,12655:2,15992:3,14047:2|Blacksmith Hammer, Anvil
23129|World Enlarger|18660|1|260|260|270|o|0|18661||10561:1,15994:2,10558:1,10560:1,3864:1|Blacksmith Hammer, Anvil
23096|Alarm-O-Bot|18645|1|265|275|285|o|0|18654||12359:4,15994:2,8170:4,7910:1,7191:1|Blacksmith Hammer, Arclight Spanner, Anvil
23078|Goblin Jumper Cables XL|18587|1|265|285|305|o|0|18653||15994:2,18631:2,7191:2,14227:2,7910:2|
19793|Lifelike Mechanical Toad|15996|1|265|285|305|o|0|16044||12803:1,15994:4,10558:1,8170:1|Blacksmith Hammer, Arclight Spanner, Anvil
19794|Spellpower Goggles Xtreme Plus|15999|1|270|290|310|o|0|16045||10502:1,7910:4,12810:2,14047:8|Arclight Spanner, Gyromatic Micro-Adjustor
19796|Dark Iron Rifle|16004|1|275|295|315|o|0|16048||16000:2,11371:6,10546:2,12361:2,12799:2,8170:4|Blacksmith Hammer, Arclight Spanner, Black Anvil
26443|Firework Cluster Launcher|21570|1|275|295|315|o|0|21737||9060:3,9061:3,18631:1,10561:1|
26426|Large Blue Rocket Cluster|21714|5|275|275|285|o|0|21733||15992:1,8170:1|
26427|Large Green Rocket Cluster|21716|5|275|275|285|o|0|21734||15992:1,8170:1|
1319163|Large Purple Rocket Cluster|21717|5|275|275|285|o|0|286085||15992:1,8170:1|
26428|Large Red Rocket Cluster|21718|5|275|275|285|o|0|21735||15992:1,8170:1|
1319164|Large White Rocket Cluster|21719|5|275|275|285|o|0|286086||15992:1,8170:1|
1319165|Large Yellow Rocket Cluster|21720|5|275|275|285|o|0|286087||15992:1,8170:1|
1266925|Loot-A-Rang|260812|1|275|275|280|v|6875|264222|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|12359:5,16203:5|Arclight Spanner, Gyromatic Micro-Adjustor, Anvil
23079|Major Recombobulator|18637|1|275|285|295|o|0|18655||16000:2,18631:1,14047:2|
19814|Masterwork Target Dummy|16023|1|275|295|315|v|16000|16046|Xizzer Fizzbolt@1452@A;Xizzer Fizzbolt@1452@H|10561:1,16000:1,15994:2,6037:1,8170:2,14047:4|Blacksmith Hammer, Arclight Spanner, Anvil
23080|Powerful Seaforium Charge|18594|1|275|275|295|v|16000|18656|Xizzer Fizzbolt@1452@A;Xizzer Fizzbolt@1452@H|15994:2,15992:3,8170:2,159:1|
1266927|SAF-T Clever Dynamite|260814|1|275|275|295|o|0|264224||15992:2,14047:3,260813:1|Blacksmith Hammer
1266926|SAF-T Tube|260813|1|275|275|280|o|0|264223||12359:1,249726:1|Blacksmith Hammer, Arclight Spanner, Anvil
28327|Steam Tonk Controller|22728|1|275|295|315|v|8000|22729|Gelvas Grimegate@1412@A;Gelvas Grimegate@1412@H|15994:2,10561:1,10558:1|Blacksmith Hammer, Arclight Spanner, Anvil
19795|Thorium Tube|16000|1|275|295|315|v|16000|16047|Xizzer Fizzbolt@1452@A;Xizzer Fizzbolt@1452@H|12359:6|Blacksmith Hammer, Arclight Spanner, Anvil
19799|Dark Iron Bomb|16005|3|285|305|325|o|0|16049||15994:2,11371:1,15992:3,14047:3|Blacksmith Hammer, Anvil
19815|Delicate Arcanite Converter|16006|1|285|305|325|v|20000|16050|Xizzer Fizzbolt@1452@A;Xizzer Fizzbolt@1452@H|12360:1,14227:1|Blacksmith Hammer, Arclight Spanner, Anvil
23486|Dimensional Ripper - Everlook|18984|1|285|285|305|t|0|0||3860:10,18631:1,7077:4,7910:2,10586:1|Blacksmith Hammer, Arclight Spanner, Anvil
1266928|EZ-Thro Shell|260815|1|285|285|290|o|0|264225||12359:2,249429:1|Blacksmith Hammer, Anvil
1266929|EZ-Thro Thorium Grenade|260816|1|285|285|305|o|0|264226||15994:1,12359:3,15992:3,14047:3,260815:1|Blacksmith Hammer, Anvil
1317961|Satchel of Dark Iron Bombs|285278|1|285|290|295|v|5000|285288|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|16005:20,8170:6,10560:1|Anvil
19800|Thorium Shells|15997|200|285|305|325|o|0|16051||12359:2,15992:1|Blacksmith Hammer, Anvil
23489|Ultrasafe Transporter - Gadgetzan|18986|1|285|285|305|t|0|0||3860:12,18631:2,7075:4,7079:2,7909:4,9060:1|Blacksmith Hammer, Arclight Spanner, Anvil
23081|Hyper-Radiant Flame Reflector|18638|1|290|310|330|o|0|18657||11371:4,18631:3,7080:6,7910:4,12800:2|Blacksmith Hammer, Arclight Spanner, Anvil
19825|Master Engineer's Goggles|16008|1|290|310|330|o|0|16053||10500:1,12364:2,12810:4|Arclight Spanner, Gyromatic Micro-Adjustor
19819|Voice Amplification Modulator|16009|1|290|310|330|o|0|16052||16006:2,10558:1,15994:1,12799:1|Blacksmith Hammer, Arclight Spanner, Anvil
1263083|Anarchist's Workbench|279989|1|300|300|300|o|0|273117||273129:1,15994:2|Arclight Spanner
19831|Arcane Bomb|16040|3|300|320|340|o|0|16055||16006:1,12359:3,14047:1|Blacksmith Hammer, Anvil
19830|Arcanite Dragonling|16022|1|300|320|340|o|0|16054||10576:1,16006:8,12655:10,15994:6,10558:4,12810:6|Blacksmith Hammer, Arclight Spanner, Anvil
22793|Biznicks 247x128 Accurascope|18283|1|300|320|340|o|0|18290||17011:2,7076:2,16006:4,11371:6,16000:1|Blacksmith Hammer, Arclight Spanner, Anvil
24356|Bloodvine Goggles|19999|1|300|320|340|v|120000|20000|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|19726:4,19774:5,16006:2,12804:8,12810:4|Gyromatic Micro-Adjustor, Arclight Spanner
24357|Bloodvine Lens|19998|1|300|320|340|v|50000|20001|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|19726:5,19774:5,16006:1,12804:8,12810:4|Gyromatic Micro-Adjustor, Arclight Spanner
22795|Core Marksman Rifle|18282|1|300|320|340|o|0|18292||17010:4,17011:2,12360:6,16006:2,16000:2|Blacksmith Hammer, Arclight Spanner, Anvil
1266936|Dimensional Transporter - Mt. Hyjal|260823|1|300|320|340|v|100000|264233|Pexmit@2482@A;Pexmit@2482@H|3860:10,18631:1,7075:4,7082:4,251290:2|Blacksmith Hammer, Arclight Spanner, Anvil
1266934|EZ and SAF Field Transporter: Mt. Hyjal|260821|1|300|320|340|o|0|264231||260823:1,260815:1,260813:1|Blacksmith Hammer, Arclight Spanner, Anvil
1266930|EZ-Thro Dark Bomb|260817|1|300|320|340|o|0|264227||15994:2,11371:1,15992:3,14047:3,260815:1|Blacksmith Hammer, Anarchist's Workbench
1266932|EZ-Thro Field Transporter: Gadgetzan|260819|1|300|320|340|o|0|264229||18986:1,260815:1|Blacksmith Hammer, Arclight Spanner, Anarchist's Workbench
1266931|EZ-Thro Mana Bomb|260818|1|300|320|340|o|0|264228||16006:1,12359:3,14047:1,260815:1|Blacksmith Hammer, Anarchist's Workbench
22704|Field Repair Bot 74A|18232|1|300|320|340|o|0|18235||12359:12,8170:4,7191:1,7067:2,7068:1|Blacksmith Hammer, Arclight Spanner, Anvil
19833|Flawless Arcanite Rifle|16007|1|300|320|340|o|0|16056||12360:10,16000:2,7078:2,7076:2,12800:2,12810:2|Blacksmith Hammer, Arclight Spanner, Anvil
22797|Force Reactive Disk|18168|1|300|320|340|o|0|18291||12360:6,16006:2,7082:8,12803:12,7076:8|Blacksmith Hammer, Arclight Spanner, Anvil
1266937|Gnomish Poultryizer|260824|1|300|320|340|v|7500|264234|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|16204:10,14344:2,249726:2,251290:2|Arclight Spanner, Gyromatic Micro-Adjustor, Anvil
1266939|Gnomish Weather Machine|260826|1|300|320|340|o|0|264236||7076:2,7078:2,7082:2,7080:2,248822:2|Arclight Spanner, Gyromatic Micro-Adjustor, Anvil
1306547|Hyper Deluxe Sniper Rifle Mk XVII|279273|1|300|310|325|o|0|279322||274030:4,251290:2,251291:10,12800:1|Arclight Spanner, Gyromatic Micro-Adjustor, Anarchist's Workbench
1266933|SAF-T Emergency Ripper: Everlook|260820|1|300|320|340|o|0|264230||18984:1,260813:2|Blacksmith Hammer, Arclight Spanner, Anarchist's Workbench
1306546|SAF-T Ultra Precision Scope|279272|1|300|310|325|o|0|279321||251290:1,251291:12|Arclight Spanner, Gyromatic Micro-Adjustor, Anarchist's Workbench
1226213|Semisafe Transporter: New Avalon|238781|1|300|305|305|o|0|238789||16006:1,18631:2,10560:1,10561:2,10588:2,12811:1|Arclight Spanner, Gyromatic Micro-Adjustor
1266940|Stealthman 52|260827|1|300|320|340|v|7500|264237|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|7082:6,16204:6,248820:2,251290:2,248823:4|Arclight Spanner, Gyromatic Micro-Adjustor, Anvil
1293849|Swiftfeather Arrow|274387|200|300|310|320|o|0|274389||251291:8,17056:5,7069:1|Anarchist's Workbench
1293850|Swiftstrike Shot|274388|200|300|310|320|o|0|274390||251291:8,12365:8,7067:1|Anarchist's Workbench
23082|Ultra-Flash Shadow Reflector|18639|1|300|320|340|o|0|18658||11371:8,18631:4,12803:6,12808:4,12800:2,12799:2|Blacksmith Hammer, Arclight Spanner, Anvil
1266938|Ultralight Goblin Glider|260825|1|300|320|340|v|7500|264235|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|249431:2,249726:2,249429:8,12359:8|Arclight Spanner, Gyromatic Micro-Adjustor, Anvil
1266935|Ultrasafe Rechargeable Battery|260822|1|300|320|340|v|7500|264232|Fizzlefuse@1413@H;Fritz Fizzle@1433@A|249410:2,249426:1,249431:1,12359:3,3860:1,248822:1|Arclight Spanner, Gyromatic Micro-Adjustor, Anvil
]==]
R[333] = [==[
430409|Blackfathom Mana Oil|211848|1||100|120|o|0|0||3372:1,10939:1,10940:5|Runed Silver Rod
1217203|Enchant Bracer - Agility|0|1||320|360|o|0|0||20725:2,16204:10,16203:2,7082:2|Runed Arcanite Rod
439134|Greater Mystic Wand|217287|1||195|235|o|0|0||11291:1,11135:1,11137:1|Runed Golden Rod
1213607|Scroll: Wrath of the Swarm|233995|1||320|360|o|0|0||16203:1,14047:1|Runed Arcanite Rod
446243|Sigil of Living Dreams|221028|1||250|260|o|0|0||11176:5|Runed Truesilver Rod
1245320|Dust to Motes|247786|3|1|10|15|a|0|0||10940:1|Runed Copper Rod
7418|Enchant Bracer - Inferior Stamina|0|1|1|20|25|a|0|0||247786:1|Runed Copper Rod
7428|Enchant Bracer - Minor Deflect|0|1|1|80|120|a|0|0||10938:1|Runed Copper Rod
1245321|Novice's Practice Wand|247789|1|1|10|15|a|0|0||4470:1,247786:1|Runed Copper Rod
7421|Runed Copper Rod|6218|1|1|5|10|a|0|0||6217:1,247786:1|
25124|Minor Wizard Oil|20744|1|5|30|65|v|500|20758|Jessara Cordell@1453@A;Nata Dawnstrider@1456@H|10940:1,17034:1,3371:1|Runed Copper Rod
14293|Lesser Magic Wand|11287|1|10|75|115|t|50|0||4470:1,10938:1|Runed Copper Rod
7420|Enchant Chest - Inferior Stamina|0|1|15|70|110|t|50|0||10940:1|Runed Copper Rod
7443|Enchant Chest - Minor Intellect|0|1|20|80|120|v|300|6342|Jessara Cordell@1453@A;Nata Dawnstrider@1456@H|10938:1|Runed Copper Rod
1230643|Enchanted Lute|279976|1|20|20|20|t|100|0||4470:1,10940:1|
7426|Enchant Chest - Minor Absorption|0|1|40|90|130|t|100|0||10938:1|Runed Copper Rod
7454|Enchant Cloak - Minor Resistance|0|1|45|95|135|t|100|0||10940:1,10938:1|Runed Copper Rod
7457|Enchant Bracer - Minor Stamina|0|1|50|100|140|t|250|0||10940:2|Runed Copper Rod
7766|Enchant Bracer - Minor Spirit|0|1|60|105|145|o|0|6344||10938:1|Runed Copper Rod
7748|Enchant Chest - Lesser Stamina|0|1|60|105|145|t|250|0||10940:1,10938:1|Runed Copper Rod
1248458|Enchant Bracer - Minor Intellect|0|1|70|110|150|o|0|249474||10938:1|Runed Copper Rod
7771|Enchant Cloak - Minor Protection|0|1|70|110|150|t|200|6345||10940:2|Runed Copper Rod
14807|Greater Magic Wand|11288|1|70|110|150|t|200|0||4470:1,10938:2|Runed Copper Rod
7779|Enchant Bracer - Minor Agility|0|1|80|115|155|t|400|0||10940:1,10938:2|Runed Copper Rod
7782|Enchant Bracer - Minor Strength|0|1|80|115|155|o|0|6347||10940:3|Runed Copper Rod
7776|Enchant Chest - Lesser Intellect|0|1|80|115|155|v|400|6346|Kithas@1454@H|10938:2|Runed Copper Rod
1248459|Enchant Bracer - Minor Healing Power|0|1|90|120|160|o|0|249475||10938:2|Runed Copper Rod
7786|Enchant Weapon - Minor Beastslayer|0|1|90|120|160|o|0|6348||10940:2,10939:1|Runed Copper Rod
7788|Enchant Weapon - Minor Striking|0|1|90|120|160|t|500|0||10940:1,10938:1,10978:1|Runed Copper Rod
7793|Enchant 2H Weapon - Lesser Intellect|0|1|100|130|170|v|500|6349|Nata Dawnstrider@1456@H;Tilli Thistlefuzz@1455@A|10938:4|Runed Copper Rod
7745|Enchant 2H Weapon - Minor Impact|0|1|100|130|170|t|500|0||10940:1,10978:1|Runed Copper Rod
7795|Runed Silver Rod|6339|1|100|130|170|t|1000|0||6338:1,10940:3,10938:4,1210:1|
13378|Enchant Shield - Minor Stamina|0|1|105|130|170|t|600|0||10998:1,10940:1|Runed Copper Rod
13380|Enchant 2H Weapon - Lesser Spirit|0|1|110|135|175|o|0|11038||10998:1,10940:3|Runed Copper Rod
13419|Enchant Cloak - Minor Agility|0|1|110|135|175|v|800|11039|Dalria@1440@A;Kulwia@1442@H|10998:1|Runed Silver Rod
13421|Enchant Cloak - Lesser Protection|0|1|115|140|180|t|800|0||10940:3,10978:1|Runed Copper Rod
13464|Enchant Shield - Lesser Protection|0|1|115|140|180|o|0|11081||10940:1,10978:1|Runed Silver Rod
7859|Enchant Bracer - Lesser Spirit|0|1|120|145|185|o|0|6375||10998:1|Runed Silver Rod
7857|Enchant Chest - Stamina|0|1|120|145|185|t|1000|0||10940:2,10998:1|Runed Silver Rod
448624|Scroll of Spatial Mending|220792|1|120|120|160|o|0|223163||4470:1,10940:4|Runed Silver Rod
7867|Enchant Boots - Minor Agility|0|1|125|150|190|v|1000|6377|Nata Dawnstrider@1456@H;Zixil@1424@A|10940:3,10998:1|Runed Silver Rod
7863|Enchant Boots - Minor Stamina|0|1|125|150|190|t|1400|6376||10940:4|Runed Silver Rod
7861|Enchant Cloak - Lesser Fire Resistance|0|1|125|150|190|t|1250|0||6371:1,10998:1|Runed Silver Rod
13501|Enchant Bracer - Lesser Stamina|0|1|130|155|195|t|1500|0||11083:1|Runed Silver Rod
13485|Enchant Shield - Lesser Spirit|0|1|130|155|195|t|1500|0||10998:1,10940:2|Runed Silver Rod
1248752|Mystic Mushroom|249396|1|130|140|180|v|3250|249476|Beneris@1413@H;Alynsia@1433@A|10978:1,10939:2,10940:5,4605:1|Runed Silver Rod
1248755|Polished Driftwood Icon|249398|1|130|140|180|v|3250|249478|Beneris@1413@H;Alynsia@1433@A|11084:1,10939:2,10940:3,4470:1|Runed Silver Rod
1248754|Tenets of the Silver Hand|249397|1|130|140|180|v|3250|249477|Beneris@1413@H;Alynsia@1433@A|11084:1,10939:1,10940:2,3013:5|Runed Silver Rod
13522|Enchant Cloak - Lesser Shadow Resistance|0|1|135|160|200|o|0|11098||10998:1,6048:1|Runed Silver Rod
1263056|Arcane Salvager|279985|1|140|140|140|o|0|273103||11137:2,11174:1|Runed Golden Rod
1248460|Enchant Bracer - Lesser Agility|0|1|140|165|205|v|10000|249486|Molkar@1443@A;Molkar@1443@H|11134:1|Runed Silver Rod
13536|Enchant Bracer - Lesser Strength|0|1|140|165|205|v|2500|11101|Dalria@1440@A;Kulwia@1442@H|11083:1|Runed Silver Rod
13538|Enchant Chest - Lesser Absorption|0|1|140|165|205|t|2500|0||10940:1,10998:1,11084:1|Runed Silver Rod
1248757|Enchant Weapon - Insight|0|1|140|140|180|v|3500|249479|Beneris@1413@H;Alynsia@1433@A|10940:10,11084:4,11082:4,249391:4,249399:4|Runed Silver Rod
13503|Enchant Weapon - Lesser Striking|0|1|140|165|205|t|2000|0||11083:1,11084:1|Runed Silver Rod
1248760|Enchant Weapon - Recovery|0|1|140|140|180|v|3500|249480|Beneris@1413@H;Alynsia@1433@A|11083:6,11084:4,11082:6,249391:4,2775:4|Runed Silver Rod
1248805|Enchant Weapon - Revelation|0|1|140|140|180|v|3500|249481|Beneris@1413@H;Alynsia@1433@A|11083:8,11084:6,11082:2,249409:4,249410:4|Runed Silver Rod
1248703|Glimmering Staff|249392|1|140|140|180|v|3500|249482|Beneris@1413@H;Alynsia@1433@A|11084:4,10978:2,11291:4,11082:1,10940:5,249391:3|Runed Silver Rod
1248745|Orb of Mystic Insight|249394|1|140|140|180|v|3500|249484|Beneris@1413@H;Alynsia@1433@A|10978:2,11082:2,10940:5|Runed Silver Rod
1248748|Orb of Souls|249395|1|140|140|180|v|3500|249485|Beneris@1413@H;Alynsia@1433@A|10978:2,11082:2,11083:2|Runed Silver Rod
1248739|Soulstaff|249393|1|140|140|180|v|3500|249483|Beneris@1413@H;Alynsia@1433@A|11084:2,10978:1,11291:4,11082:1,11083:6,1210:2|Runed Silver Rod
13529|Enchant 2H Weapon - Lesser Impact|0|1|145|170|210|t|2400|0||11083:1,11084:1|Runed Silver Rod
13607|Enchant Chest - Intellect|0|1|145|170|210|t|2400|0||11082:1|Runed Silver Rod
13620|Enchant Gloves - Fishing|0|1|145|170|210|o|0|11152||11083:1,6370:1|Runed Silver Rod
13617|Enchant Gloves - Herbalism|0|1|145|170|210|o|0|11151||11083:1,3356:1|Runed Silver Rod
13612|Enchant Gloves - Mining|0|1|145|170|210|o|0|11150||11083:1,2772:1|Runed Silver Rod
13622|Enchant Bracer - Lesser Intellect|0|1|150|175|215|t|2500|0||11082:1|Runed Silver Rod
13626|Enchant Chest - Minor Stats|0|1|150|175|215|t|2500|0||10998:1,11083:1,11084:1|Runed Silver Rod
25125|Minor Mana Oil|20745|1|150|160|180|v|3000|20752|Jessara Cordell@1453@A;Nata Dawnstrider@1456@H|11083:1,17034:2,3372:1|Runed Silver Rod
13628|Runed Golden Rod|11130|1|150|175|215|t|2500|0||11128:1,5500:1,11082:1,11083:1|
13635|Enchant Cloak - Defense|0|1|155|175|215|t|2600|0||11138:1,11083:1|Runed Golden Rod
13631|Enchant Shield - Lesser Stamina|0|1|155|175|215|t|2600|0||11134:1|Runed Golden Rod
14809|Lesser Mystic Wand|11289|1|155|175|215|t|2600|0||11291:1,11134:1|Runed Golden Rod
13637|Enchant Boots - Lesser Agility|0|1|160|180|220|t|2800|0||11083:1|Runed Golden Rod
13640|Enchant Chest - Greater Stamina|0|1|160|180|220|t|2700|0||11083:2|Runed Golden Rod
13642|Enchant Bracer - Spirit|0|1|165|185|225|t|2800|0||11134:1|Runed Golden Rod
13644|Enchant Boots - Lesser Stamina|0|1|170|190|230|t|2800|0||11083:2|Runed Golden Rod
13646|Enchant Bracer - Lesser Deflection|0|1|170|190|230|v|3000|11163|Micha Yance@1424@A;Keena@1417@H|11134:1,11083:1|Runed Golden Rod
13648|Enchant Bracer - Stamina|0|1|170|190|230|t|2800|0||11083:3|Runed Golden Rod
13657|Enchant Cloak - Fire Resistance|0|1|175|195|235|t|3000|0||11134:1,7068:1|Runed Golden Rod
13653|Enchant Weapon - Lesser Beastslayer|0|1|175|195|235|o|0|11164||5637:1,11138:1|Runed Golden Rod
13655|Enchant Weapon - Lesser Elemental Slayer|0|1|175|195|235|o|0|11165||7067:1,11138:1|Runed Golden Rod
14810|Greater Mystic Wand|217287|1|175|195|235|t|3000|0||11291:1,11134:1,11137:1|Runed Golden Rod
13661|Enchant Bracer - Strength|0|1|180|200|240|t|3600|0||11137:1|Runed Golden Rod
13659|Enchant Shield - Spirit|0|1|180|200|240|t|3200|0||11134:1,11137:1|Runed Golden Rod
13663|Enchant Chest - Greater Intellect|0|1|185|205|245|t|3800|0||11134:1|Runed Golden Rod
1248461|Twisted Nether Wand|249144|1|185|205|245|o|0|249487||11174:1,11176:1,11291:1|Runed Golden Rod
13687|Enchant Boots - Lesser Spirit|0|1|190|210|250|o|0|11167||11134:2|Runed Golden Rod
1248497|Enchant Bracer - Agility|0|1|190|225|265|o|0|249488||11137:1|Runed Golden Rod
21931|Enchant Weapon - Winter's Might|0|1|190|210|250|o|0|17725||11135:1,11137:1,11139:1,3819:1|Runed Golden Rod
13689|Enchant Shield - Lesser Block|0|1|195|215|255|o|0|11168||11135:1,11137:1,11139:1|Runed Golden Rod
13693|Enchant Weapon - Striking|0|1|195|215|255|t|4000|0||11135:1,11139:1|Runed Golden Rod
13695|Enchant 2H Weapon - Impact|0|1|200|220|260|t|4000|0||11137:2,11139:1|Runed Golden Rod
13700|Enchant Chest - Lesser Stats|0|1|200|220|260|t|4000|0||11135:1,11137:1,11139:1|Runed Golden Rod
13698|Enchant Gloves - Skinning|0|1|200|220|260|o|0|11166||11137:1,7392:1|Runed Golden Rod
25126|Lesser Wizard Oil|20746|1|200|210|230|v|4000|20753|Jessara Cordell@1453@A;Nata Dawnstrider@1456@H|11137:1,17035:2,3372:1|Runed Golden Rod
13702|Runed Truesilver Rod|11145|1|200|220|260|t|4000|0||11144:1,7971:1,11135:1,11137:1|
1248498|Enchant Bracer - Lesser Healing Power|0|1|205|225|265|v|10000|249489|Molkar@1443@A;Molkar@1443@H|11134:2|Runed Truesilver Rod
13746|Enchant Cloak - Greater Defense|0|1|205|225|265|t|4200|0||11137:1|Runed Truesilver Rod
13794|Enchant Cloak - Resistance|0|1|205|225|265|t|4200|0||11174:1|Runed Truesilver Rod
1248510|Enchant 2H Weapon - Lesser Agility|0|1|210|230|270|o|0|249511||11137:2,11139:1,11174:1|Runed Truesilver Rod
13822|Enchant Bracer - Intellect|0|1|210|230|270|t|4400|0||11174:1|Runed Truesilver Rod
13815|Enchant Gloves - Agility|0|1|210|230|270|t|4400|0||11137:1|Runed Truesilver Rod
1249059|Enchant Necklace - Agility|0|1|210|225|265|v|5250|249504|Beneris@1413@H;Alynsia@1433@A|11175:2,11178:8,11176:6,249410:4,249430:4|Runed Truesilver Rod
1249060|Enchant Necklace - Deflection|0|1|210|225|265|v|5250|249505|Beneris@1413@H;Alynsia@1433@A|11175:8,11178:2,11176:2,249409:4,249430:4|Runed Truesilver Rod
1249058|Enchant Necklace - Healing Power|0|1|210|225|265|v|5250|249503|Beneris@1413@H;Alynsia@1433@A|11175:3,11178:5,11176:4,249391:4,249424:4|Runed Truesilver Rod
1249057|Enchant Necklace - Spell Power|0|1|210|225|265|v|5250|249502|Beneris@1413@H;Alynsia@1433@A|11175:5,11178:3,11176:8,249409:4,249430:4|Runed Truesilver Rod
1249019|Enchant Necklace - Strength|0|1|210|225|265|v|5250|249496|Beneris@1413@H;Alynsia@1433@A|11175:4,11178:4,11176:10,249410:4,249425:4|Runed Truesilver Rod
13817|Enchant Shield - Stamina|0|1|210|230|270|o|0|11202||11137:2|Runed Truesilver Rod
1249006|Libram of Invocation|249442|1|210|225|265|v|5250|249494|Beneris@1413@H;Alynsia@1433@A|11178:3,11175:3,11176:4,249430:2,249409:1,2289:4|Runed Silver Rod
1248974|Talons of Wrath|249441|1|210|225|265|v|5250|249493|Beneris@1413@H;Alynsia@1433@A|11178:2,11175:4,11176:6,249430:2,249409:1,11291:1|Runed Silver Rod
1249015|Totem of Ancestral Protection|249443|1|210|225|265|v|5250|249495|Beneris@1413@H;Alynsia@1433@A|11178:4,11175:2,11176:2,249432:4,249410:2,11291:2|Runed Silver Rod
1248509|Dreambough Wand|249234|1|215|235|275|o|0|249512||11174:2,11137:1,11291:1|Runed Truesilver Rod
13836|Enchant Boots - Stamina|0|1|215|235|275|t|4600|0||11137:2|Runed Truesilver Rod
13841|Enchant Gloves - Advanced Mining|0|1|215|235|275|o|0|11203||11137:2,6037:1|Runed Truesilver Rod
1249064|Dreamstaff|249454|1|220|225|265|v|5500|249507|Beneris@1413@H;Alynsia@1433@A|11178:4,11177:4,11291:4,11175:6,11176:8,249409:2,249430:4|Runed Silver Rod
1248511|Enchant 2H Weapon - Lesser Strength|0|1|220|240|280|o|0|249513||11137:1,11139:1,11174:2|Runed Truesilver Rod
13846|Enchant Bracer - Greater Spirit|0|1|220|240|280|o|0|11204||11174:1,11137:1|Runed Truesilver Rod
1249071|Enchant Chest - Absorption|0|1|220|225|265|v|5500|249510|Beneris@1413@H;Alynsia@1433@A|11176:10,11175:4,11178:2|Runed Silver Rod
13858|Enchant Chest - Superior Stamina|0|1|220|240|280|t|4800|0||11137:3|Runed Truesilver Rod
1249061|Radiant Staff|249453|1|220|225|265|v|5500|249506|Beneris@1413@H;Alynsia@1433@A|11178:6,11177:2,11291:4,11175:4,11176:6,249409:2,249430:4|Runed Silver Rod
1249069|Truesilver Conduit|249455|1|220|225|265|v|5500|249508|Beneris@1413@H;Alynsia@1433@A|11178:3,11177:1,11291:2,11175:2,11176:3,249409:1,249430:2|Runed Silver Rod
1249070|Twisting Essence Jar|249456|1|220|225|265|v|5500|249509|Beneris@1413@H;Alynsia@1433@A|6037:4,11175:12,11135:12,249409:1,249430:2|Runed Silver Rod
13890|Enchant Boots - Minor Speed|0|1|225|245|285|t|5000|0||11177:1,7909:1,11174:1|Runed Truesilver Rod
435903|Enchant Chest - Retricutioner|0|1|225|200|240|o|0|215138||11177:1,11176:2|Runed Golden Rod
13882|Enchant Cloak - Lesser Agility|0|1|225|245|285|o|0|11206||11174:1|Runed Truesilver Rod
13868|Enchant Gloves - Advanced Herbalism|0|1|225|245|285|o|0|11205||11137:2,8838:1|Runed Truesilver Rod
13887|Enchant Gloves - Strength|0|1|225|245|285|t|5000|0||11174:1,11137:2|Runed Truesilver Rod
435481|Enchant Weapon - Dismantle|0|1|225|200|235|o|0|215129||11174:4,5637:2,11177:2|Runed Golden Rod
439156|Sigil of Innovation|217308|1|225|225|230|o|0|215141||11137:5|Runed Golden Rod
13917|Enchant Chest - Superior Intellect|0|1|230|250|290|t|5400|0||11175:1|Runed Truesilver Rod
13905|Enchant Shield - Greater Spirit|0|1|230|250|290|t|5400|0||11174:2,11176:1|Runed Truesilver Rod
13915|Enchant Weapon - Demonslaying|0|1|230|250|290|o|0|11208||11177:1,11176:1,9224:1|Runed Truesilver Rod
13935|Enchant Boots - Agility|0|1|235|255|295|t|5800|0||11175:1|Runed Truesilver Rod
13931|Enchant Bracer - Deflection|0|1|235|255|295|v|5800|11223|Banalash@1435@H;Mythrin'dir@1457@A|11174:2,11176:1|Runed Truesilver Rod
13933|Enchant Shield - Frost Resistance|0|1|235|255|295|o|0|11224||11178:1,3829:1|Runed Truesilver Rod
13937|Enchant 2H Weapon - Greater Impact|0|1|240|260|300|t|6200|0||11178:1,11176:1|Runed Truesilver Rod
1248500|Enchant Bracer - Greater Agility|0|1|240|260|300|o|0|249514||11176:3,11174:1|Runed Truesilver Rod
13939|Enchant Bracer - Greater Strength|0|1|240|260|300|t|6200|0||11176:1,11174:2|Runed Truesilver Rod
13945|Enchant Bracer - Greater Stamina|0|1|245|265|305|o|0|11225||11176:3|Runed Truesilver Rod
13941|Enchant Chest - Stats|0|1|245|265|305|t|6200|0||11178:1,11176:1,11175:1|Runed Truesilver Rod
13943|Enchant Weapon - Greater Striking|0|1|245|265|305|t|6200|0||11178:1,11175:1|Runed Truesilver Rod
1248505|Lesser Eternal Wand|249232|1|245|265|305|o|0|249515||16202:1,11176:1,11291:1|Runed Truesilver Rod
1248528|Enchant Gloves - Advanced Skinning|0|1|250|270|310|o|0|249516||11176:2,15407:1|Runed Truesilver Rod
13948|Enchant Gloves - Minor Haste|0|1|250|270|310|t|6500|0||11178:1,8153:1|Runed Truesilver Rod
13947|Enchant Gloves - Riding Skill|0|1|250|270|310|o|0|11226||11178:1,11176:2|Runed Truesilver Rod
17181|Enchanted Leather|12810|1|250|250|260|t|10000|0||8170:1,16202:1|Runed Truesilver Rod
17180|Enchanted Thorium|12655|1|250|250|260|t|10000|0||12359:1,11176:3|Runed Truesilver Rod
25127|Lesser Mana Oil|20747|1|250|260|280|v|10000|20754|Kania@1451@A;Kania@1451@H|11176:1,8831:1,8925:1|Runed Truesilver Rod
20008|Enchant Bracer - Greater Intellect|0|1|255|275|315|o|0|16214||16202:2|Runed Truesilver Rod
20020|Enchant Boots - Greater Stamina|0|1|260|280|320|o|0|16215||11176:6|Runed Truesilver Rod
1249114|Dormant Heart of the Mountain|249473|1|265|285|325|o|0|249521||11382:1,7080:1,14343:3|Black Forge
20014|Enchant Cloak - Greater Resistance|0|1|265|285|325|o|0|16216||16202:1,7077:1,7075:1,7079:1,7081:1,7972:1|Runed Truesilver Rod
20017|Enchant Shield - Greater Stamina|0|1|265|285|325|v|12000|16217|Mythrin'dir@1457@A;Daniel Bartlett@1458@H|11176:6|Runed Truesilver Rod
13898|Enchant Weapon - Fiery Weapon|0|1|265|285|325|o|0|11207||11177:2,7078:1|Runed Truesilver Rod
1249107|Frozen Heart of the Mountain|249469|1|265|285|325|o|0|249519||11382:1,12808:1,14343:3|Black Forge
1249112|Molten Heart of the Mountain|249470|1|265|285|325|o|0|249520||11382:1,7076:1,14343:3|Black Forge
15596|Smoking Heart of the Mountain|11811|1|265|285|325|o|0|11813||11382:1,7078:1,14343:3|Black Forge
20009|Enchant Bracer - Superior Spirit|0|1|270|290|330|o|0|16218||16202:2,11176:7|Runed Truesilver Rod
20012|Enchant Gloves - Greater Agility|0|1|270|290|330|o|0|16219||16202:2,16204:2|Runed Truesilver Rod
1248650|Brilliant Wand|249385|1|275|320|360|v|6875|249537|Beneris@1413@H;Alynsia@1433@A|16203:1,16204:3,14344:2,11291:1|Runed Arcanite Rod, Arcane Forge
463869|Conductive Shield Coating|228980|1|275|285|305|o|0|228981||16204:2,4625:1,8925:1|Runed Truesilver Rod
20024|Enchant Boots - Spirit|0|1|275|295|335|o|0|16220||16203:2,16202:1|Runed Truesilver Rod
20026|Enchant Chest - Major Stamina|0|1|275|295|335|v|16000|16221|Qia@1452@A;Qia@1452@H|16204:6,14343:1|Runed Truesilver Rod
1248515|Greater Eternal Wand|249237|1|275|285|305|o|0|249522||16203:2,16204:1,11291:1|Runed Truesilver Rod
25128|Wizard Oil|20750|1|275|285|305|v|20000|20755|Kania@1451@A;Kania@1451@H|16204:3,4625:2,8925:1|Runed Truesilver Rod
1231139|Enchant 2H Weapon - Grand Arcanist|0|1|280|305|310|o|0|241195||14344:10,12811:4,20725:4,12938:1|Runed Arcanite Rod
1232172|Enchant 2H Weapon - Grand Inquisitor|0|1|280|305|310|o|0|242361||14344:10,12811:6,20725:4,12938:1|Runed Arcanite Rod
1328948|Enchant Boots - Speed|0|1|280|280|300|v|6200|289560|Beneris@1413@H;Alynsia@1433@A|11178:2,11176:8,11175:2,12361:1|Runed Truesilver Rod
20016|Enchant Shield - Superior Spirit|0|1|280|300|340|o|0|16222||16203:2,16204:4|Runed Truesilver Rod
1231128|Enchant Weapon - Grand Crusader|0|1|280|305|310|o|0|241191||14344:5,12811:2,20725:2,12938:1|Runed Arcanite Rod
1231164|Enchant Weapon - Grand Sorcerer|0|1|280|305|310|o|0|241201||14344:6,12811:3,20725:2,12938:1|Runed Arcanite Rod
20015|Enchant Cloak - Superior Defense|0|1|285|305|345|v|20000|16224|Lorelae Wintersong@1450@A;Lorelae Wintersong@1450@H|16204:8|Runed Truesilver Rod
20029|Enchant Weapon - Icy Chill|0|1|285|305|345|o|0|16223||14343:4,7080:1,7082:1,13467:1|Runed Truesilver Rod
27837|Enchant 2H Weapon - Agility|0|1|290|310|350|v|25000|22392|Meilosh@1448@A;Meilosh@1448@H|14344:10,16203:6,16204:14,7082:4|Runed Arcanite Rod
1248668|Enchant 2H Weapon - Strength|0|1|290|295|300|o|0|249523||14344:8,16203:10,16204:8,12363:4|Runed Arcanite Rod
23801|Enchant Bracer - Mana Regeneration|0|1|290|310|350|v|30000|19446|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|16204:16,16203:4,7080:2|Runed Arcanite Rod
20028|Enchant Chest - Major Intellect|0|1|290|310|350|o|0|16242||16203:3,14343:1|Runed Truesilver Rod
23800|Enchant Weapon - Agility|0|1|290|310|350|v|30000|19445|Meilosh@1448@A;Meilosh@1448@H|14344:6,16203:6,16204:4,7082:2|Runed Arcanite Rod
23799|Enchant Weapon - Strength|0|1|290|310|350|v|30000|19444||14344:6,16203:6,16204:4,7076:2|Runed Arcanite Rod
20051|Runed Arcanite Rod|16207|1|290|310|350|v|22000|16243|Lorelae Wintersong@1450@A;Lorelae Wintersong@1450@H|16206:1,13926:1,16204:10,16203:4,14343:4,14344:2|
463866|Sigil of Flowing Waters|228978|1|290|305|320|o|0|228979||16204:1|Runed Truesilver Rod
20030|Enchant 2H Weapon - Superior Impact|0|1|295|315|355|o|0|16247||14344:4,16204:10|Runed Arcanite Rod
20023|Enchant Boots - Greater Agility|0|1|295|315|355|o|0|16245||16203:8|Runed Truesilver Rod
1248599|Enchant Bracer - Superior Agility|0|1|295|315|355|o|0|249524||16204:3,16203:3,14344:1|Runed Truesilver Rod
20010|Enchant Bracer - Superior Strength|0|1|295|315|355|o|0|16246||16204:6,16203:6|Runed Truesilver Rod
20013|Enchant Gloves - Greater Strength|0|1|295|315|355|o|0|16244||16203:4,16204:4|Runed Truesilver Rod
1294054|Enchant Gloves - Lotus Claw|0|1|295|295|300|v|5000|274424|Dala Fairmaw@2482@A;Dala Fairmaw@2482@H|248822:1,14343:2,16204:12,16202:4|Runed Arcanite Rod
20033|Enchant Weapon - Unholy Weapon|0|1|295|315|355|o|0|16248||14344:4,12808:4|Runed Arcanite Rod
1263082|Arcane Forge|279987|1|300|300|300|o|0|273116||273128:1,14344:2,16203:4|
25130|Brilliant Mana Oil|20748|1|300|310|330|v|40000|20757|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|14344:2,8831:3,18256:1|Runed Arcanite Rod
25129|Brilliant Wizard Oil|20749|1|300|310|330|v|40000|20756|Rin'wosho the Trader@1434@A;Rin'wosho the Trader@1434@H|14344:2,4625:3,18256:1|Runed Arcanite Rod
20036|Enchant 2H Weapon - Major Intellect|0|1|300|320|360|o|0|16249||16203:12,14344:2|Runed Arcanite Rod
20035|Enchant 2H Weapon - Major Spirit|0|1|300|320|360|o|0|16255||16203:12,14344:2|Runed Arcanite Rod
1248636|Enchant 2H Weapon - Mighty Healing Power|0|1|300|320|360|v|7500|249526|Beneris@1413@H;Alynsia@1433@A|248819:4,16203:6,249726:4,249274:4,20725:4,248820:4|Runed Arcanite Rod
1248607|Enchant 2H Weapon - Mighty Spell Power|0|1|300|320|360|v|7500|249525|Beneris@1413@H;Alynsia@1433@A|248819:4,16203:6,7076:4,12808:4,20725:4,248820:2|Runed Arcanite Rod
1219580|Enchant 2H Weapon - Spellblasting|0|1|300|320|360|v|7500|274394|Beneris@1413@H;Alynsia@1433@A|20725:3,16204:24,12938:1,8831:6|Runed Arcanite Rod
1220624|Enchant Bracer - Greater Spellpower|0|1|300|320|360|v|7500|274401|Beneris@1413@H;Alynsia@1433@A|16203:3,16204:9,12808:12,8831:2|Runed Arcanite Rod
23802|Enchant Bracer - Healing Power|0|1|300|320|360|v|60000|19447|Argent Quartermaster Hasana@1420@A;Argent Quartermaster Hasana@1420@H|14344:2,16204:20,16203:4,12803:6|Runed Arcanite Rod
1248665|Enchant Bracer - Superior Deflection|0|1|300|320|360|v|7500|249539|Beneris@1413@H;Alynsia@1433@A|14344:3|Runed Truesilver Rod
1248661|Enchant Bracer - Superior Intellect|0|1|300|320|360|v|7500|249538|Beneris@1413@H;Alynsia@1433@A|16203:10|Runed Truesilver Rod
20011|Enchant Bracer - Superior Stamina|0|1|300|320|360|o|0|16251||16204:15|Runed Truesilver Rod
20025|Enchant Chest - Greater Stats|0|1|300|320|360|o|0|16253||14344:4,16204:15,16203:10|Runed Arcanite Rod
1219587|Enchant Cloak - Agility|0|1|300|320|360|v|7500|274399|Beneris@1413@H;Alynsia@1433@A|16203:3,16204:9,7078:1|Runed Arcanite Rod
25086|Enchant Cloak - Dodge|0|1|300|320|360|o|0|20736||20725:3,14344:8,12809:8|Runed Arcanite Rod
25081|Enchant Cloak - Greater Fire Resistance|0|1|300|320|360|v|100000|20732|Kania@1451@A;Kania@1451@H|20725:3,14344:8,7078:4|Runed Arcanite Rod
25082|Enchant Cloak - Greater Nature Resistance|0|1|300|320|360|v|100000|20733|Kania@1451@A;Kania@1451@H|20725:2,14344:8,12803:4|Runed Arcanite Rod
25083|Enchant Cloak - Stealth|0|1|300|320|360|o|0|20734||20725:3,14344:8,13468:2|Runed Arcanite Rod
25084|Enchant Cloak - Subtlety|0|1|300|320|360|o|0|20735||20725:4,14344:6,11754:2|Runed Arcanite Rod
1213626|Enchant Gloves - Arcane Power|0|1|300|320|360|v|7500|249534|Beneris@1413@H;Alynsia@1433@A|20725:2,14344:5,12753:2|Runed Arcanite Rod
25078|Enchant Gloves - Fire Power|0|1|300|320|360|o|0|20729||20725:2,14344:10,7078:4|Runed Arcanite Rod
25074|Enchant Gloves - Frost Power|0|1|300|320|360|o|0|20728||20725:3,14344:10,7080:4|Runed Arcanite Rod
25079|Enchant Gloves - Healing Power|0|1|300|320|360|o|0|20730||20725:3,14344:8,12811:1|Runed Arcanite Rod
1213622|Enchant Gloves - Holy Power|0|1|300|320|360|v|7500|249536|Beneris@1413@H;Alynsia@1433@A|20725:2,14344:5,13180:5,12735:2|Runed Arcanite Rod
1248645|Enchant Gloves - Natural Power|0|1|300|320|360|v|7500|249535|Beneris@1413@H;Alynsia@1433@A|20725:2,14344:5,248822:4|Runed Arcanite Rod
25073|Enchant Gloves - Shadow Power|0|1|300|320|360|o|0|20727||20725:3,14344:10,12808:6|Runed Arcanite Rod
25080|Enchant Gloves - Superior Agility|0|1|300|320|360|o|0|20731||20725:3,14344:8,7082:4|Runed Arcanite Rod
1248640|Enchant Gloves - Superior Strength|0|1|300|320|360|v|7500|274398|Beneris@1413@H;Alynsia@1433@A|20725:4,16203:8,7076:4|Runed Arcanite Rod
25072|Enchant Gloves - Threat|0|1|300|320|360|o|0|20726||20725:4,14344:6,18512:8|Runed Arcanite Rod
1219578|Enchant Off-Hand - Excellent Spirit|0|1|300|320|360|o|0|274392||20725:2,16204:18,7080:2|Runed Arcanite Rod
1219577|Enchant Off-Hand - Superior Intellect|0|1|300|320|360|o|0|274391||20725:2,16204:18,7082:2|Runed Arcanite Rod
1219579|Enchant Off-Hand - Wisdom|0|1|300|320|360|v|7500|274393|Beneris@1413@H;Alynsia@1433@A|14344:6,16204:18,7082:1,7080:1|Runed Arcanite Rod
1220623|Enchant Shield - Critical Strike|0|1|300|320|360|o|0|274400||14344:5,16204:15,12938:1|Runed Arcanite Rod
1219581|Enchant Shield - Excellent Stamina|0|1|300|320|360|o|0|274395||14344:6,16204:18,7076:2|Runed Arcanite Rod
463871|Enchant Shield - Law of Nature|0|1|300|320|360|o|0|228982||14344:4,16203:12,7078:4,7080:4,7076:1,12811:1|Runed Arcanite Rod
20034|Enchant Weapon - Crusader|0|1|300|320|360|o|0|16252||14344:4,12811:2|Runed Arcanite Rod
22750|Enchant Weapon - Healing Power|0|1|300|320|360|o|0|18260||14344:4,16203:8,12803:6,7080:6,12811:1|Runed Arcanite Rod
20032|Enchant Weapon - Lifestealing|0|1|300|320|360|o|0|16254||14344:6,12808:6,12803:6|Runed Arcanite Rod
23804|Enchant Weapon - Mighty Intellect|0|1|300|320|360|v|100000|19449||14344:15,16203:12,16204:20|Runed Arcanite Rod
23803|Enchant Weapon - Mighty Spirit|0|1|300|320|360|v|80000|19448||14344:10,16203:8,16204:15|Runed Arcanite Rod
22749|Enchant Weapon - Spell Power|0|1|300|320|360|o|0|18259||14344:4,16203:12,7078:4,7080:4,7082:4,13926:2|Runed Arcanite Rod
20031|Enchant Weapon - Superior Striking|0|1|300|320|360|o|0|16250||14344:2,16203:10|Runed Arcanite Rod
1306524|Idol of Swiftness|279250|1|300|310|325|o|0|279299||274030:1,20725:1,16203:2,16204:12|Arcane Forge
1249128|Idol of the Dream|220606|1|300|320|360|v|7500|249529|Beneris@1413@H;Alynsia@1433@A|14344:2,16203:4,16204:6,249431:8,249430:4,249409:2,11291:4|Runed Arcanite Rod, Arcane Forge
1306525|Idol of the Ursine Twins|279251|1|300|310|325|o|0|279300||274030:1,20725:1,16203:2,16204:12|Arcane Forge
1249152|Libram of Holy Alacrity|228175|1|300|320|360|v|7500|249530|Beneris@1413@H;Alynsia@1433@A|14344:4,16203:3,16204:4,249431:8,249430:4,249409:2,10308:4|Runed Arcanite Rod, Arcane Forge
1306522|Libram of Infusion|279248|1|300|310|325|o|0|279297||274030:1,20725:1,16203:2,16204:12|Arcane Forge
471400|Magnificent Trollshine|232611|1|300|310|330|o|0|232610||8151:3,8152:3,14344:2,18256:1|Runed Arcanite Rod
1306521|Steadfast Libram|279247|1|300|310|325|o|0|279296||274030:1,20725:1,16203:2,16204:12|Arcane Forge
1306520|Torch of Light|279246|1|300|310|325|o|0|279295||274030:2,20725:1,14344:6,16202:5|Arcane Forge
1249154|Totem of Thunder|228176|1|300|320|360|v|7500|249532|Beneris@1413@H;Alynsia@1433@A|14344:1,16203:8,16204:10,249431:8,249430:4,249409:2,11291:4|Runed Arcanite Rod, Arcane Forge
1306523|Totem of Urgency|279249|1|300|310|325|o|0|279298||274030:1,20725:1,16203:2,16204:12|Arcane Forge
1217189|Enchant Bracer - Spell Power|0|1|320|320|360|o|0|235526||14344:2,16204:20,16203:4,7080:2,7078:2,7082:2|Runed Arcanite Rod
]==]
UF.RECIPE_ITEMS = [==[
118|Minor Healing Potion|5|
159|Refreshing Spring Water|1|5
723|Goretusk Liver|15|
724|Goretusk Liver Pie|25|
728|Recipe: Westfall Stew|50|
729|Stringy Vulture Meat|17|
730|Murloc Eye|16|
731|Goretusk Snout|27|
733|Westfall Stew|100|
765|Silverleaf|10|
769|Chunk of Boar Meat|3|
774|Malachite|15|
783|Light Hide|50|
785|Mageroyal|20|
787|Slitherskin Mackerel|1|
814|Flask of Oil|25|100
818|Tigerseye|100|
858|Lesser Healing Potion|25|
929|Healing Potion|75|
1015|Lean Wolf Flank|24|
1017|Seasoned Wolf Kabob|100|
1080|Tough Condor Meat|78|
1081|Crisp Spider Meat|50|
1082|Redridge Goulash|150|
1179|Ice Cold Milk|6|25
1205|Melon Juice|25|100
1206|Moss Agate|400|
1210|Shadowgem|250|
1251|Linen Bandage|10|
1288|Large Venom Sac|185|
1468|Murloc Fin|28|
1475|Small Venom Sac|82|
1529|Jade|700|
1645|Moonberry Juice|100|400
1705|Lesser Moonstone|600|
1708|Sweet Nectar|50|200
1710|Greater Healing Potion|125|
2251|Gooey Spider Leg|12|
2289|Scroll of Strength II|87|
2300|Embossed Leather Vest|192|
2302|Handstitched Leather Boots|29|
2303|Handstitched Leather Pants|71|
2304|Light Armor Kit|15|
2307|Fine Leather Boots|195|
2308|Fine Leather Cloak|267|
2309|Embossed Leather Boots|217|
2310|Embossed Leather Cloak|112|
2311|White Leather Jerkin|150|
2312|Fine Leather Gloves|181|
2313|Medium Armor Kit|200|
2314|Toughened Leather Armor|743|
2315|Gray Leather Boots|307|
2316|Dark Leather Cloak|408|
2317|Dark Leather Tunic|689|
2318|Light Leather|15|
2319|Medium Leather|50|
2320|Coarse Thread|2|10
2321|Fine Thread|25|100
2324|Bleach|6|25
2325|Black Dye|250|1000
2406|Pattern: Fine Leather Boots|25|
2407|Pattern: White Leather Jerkin|162|
2408|Pattern: Fine Leather Gloves|125|
2409|Pattern: Dark Leather Tunic|350|
2447|Peacebloom|10|
2449|Earthroot|20|
2450|Briarthorn|25|
2452|Swiftthistle|15|
2453|Bruiseweed|25|
2454|Elixir of Minor Strength|20|
2455|Minor Mana Potion|10|
2456|Minor Rejuvenation Potion|15|
2457|Elixir of Minor Agility|15|
2458|Elixir of Minor Fortitude|15|
2459|Swiftness Potion|25|
2553|Recipe: Elixir of Minor Agility|25|
2555|Recipe: Swiftness Potion|40|
2568|Brown Linen Vest|31|
2569|Linen Boots|87|
2570|Linen Cloak|11|
2572|Red Linen Robe|99|
2575|Red Linen Shirt|25|
2576|White Linen Shirt|75|
2577|Blue Linen Shirt|75|
2578|Barbaric Linen Vest|224|
2579|Green Linen Shirt|37|
2580|Reinforced Linen Cape|67|
2581|Heavy Linen Bandage|20|
2582|Green Woolen Vest|216|
2583|Woolen Boots|359|
2584|Woolen Cape|142|
2585|Gray Woolen Robe|638|
2587|Gray Woolen Shirt|200|
2589|Linen Cloth|13|
2592|Wool Cloth|33|
2594|Flagon of Dwarven Honeymead|375|1500
2596|Skin of Dwarven Stout|30|120
2598|Pattern: Red Linen Robe|30|
2601|Pattern: Gray Woolen Robe|100|
2604|Red Dye|12|50
2605|Green Dye|25|100
2672|Stringy Wolf Meat|4|
2673|Coyote Meat|10|
2674|Crawler Meat|12|
2675|Crawler Claw|11|
2677|Boar Ribs|15|
2678|Mild Spices|1|2
2679|Charred Wolf Meat|5|
2680|Spiced Wolf Meat|10|
2681|Roasted Boar Meat|6|
2682|Cooked Crab Claw|25|
2683|Crab Cake|25|
2684|Coyote Steak|20|
2685|Succulent Pork Ribs|75|
2686|Thunder Ale|12|50
2687|Dry Pork Ribs|25|
2692|Hot Spices|10|40
2697|Recipe: Goretusk Liver Pie|100|
2698|Recipe: Cooked Crab Claw|100|
2699|Recipe: Redridge Goulash|200|
2700|Recipe: Succulent Pork Ribs|100|
2701|Recipe: Seasoned Wolf Kabob|400|
2723|Bottle of Dalaran Noir|12|50
2770|Copper Ore|5|
2771|Tin Ore|25|
2772|Iron Ore|150|
2775|Silver Ore|75|
2776|Gold Ore|500|
2835|Rough Stone|2|
2836|Coarse Stone|15|
2838|Heavy Stone|60|
2840|Copper Bar|10|
2841|Bronze Bar|50|
2842|Silver Bar|100|
2844|Copper Mace|106|
2845|Copper Axe|109|
2847|Copper Shortsword|110|
2848|Bronze Mace|898|
2849|Bronze Axe|917|
2850|Bronze Shortsword|1136|
2851|Copper Chain Belt|56|
2852|Copper Chain Pants|67|
2853|Copper Bracers|17|
2854|Runed Copper Bracers|225|
2857|Runed Copper Belt|198|
2862|Rough Sharpening Stone|3|
2863|Coarse Sharpening Stone|10|
2864|Runed Copper Breastplate|630|
2865|Rough Bronze Leggings|577|
2866|Rough Bronze Cuirass|601|
2867|Rough Bronze Bracers|317|
2868|Patterned Bronze Bracers|507|
2869|Silvered Bronze Breastplate|1831|
2870|Shining Silver Breastplate|2935|
2871|Heavy Sharpening Stone|40|
2880|Weak Flux|25|100
2881|Plans: Runed Copper Breastplate|150|
2882|Plans: Silvered Bronze Shoulders|300|
2883|Plans: Deadly Bronze Poniard|375|
2886|Crag Boar Rib|5|
2888|Beer Basted Boar Ribs|10|
2889|Recipe: Beer Basted Boar Ribs|60|
2894|Rhapsody Malt|12|50
2924|Crocolisk Meat|16|
2934|Ruined Leather Scraps|7|
2996|Bolt of Linen Cloth|40|
2997|Bolt of Woolen Cloth|100|
3013|Scroll of Protection|25|
3030|Razor Arrow|0|1.5
3172|Boar Intestines|18|
3173|Bear Meat|15|
3174|Spider Ichor|16|
3182|Spider's Silk|387|
3220|Blood Sausage|40|
3239|Rough Weightstone|3|
3240|Coarse Weightstone|10|
3241|Heavy Weightstone|40|
3355|Wild Steelbloom|50|
3356|Kingsblood|30|
3357|Liferoot|75|
3358|Khadgar's Whisker|175|
3369|Grave Moss|25|
3371|Empty Vial|1|4
3372|Leaded Vial|10|40
3382|Minor Troll's Blood Elixir|10|
3383|Elixir of Wisdom|100|
3384|Minor Magic Resistance Potion|20|
3385|Lesser Mana Potion|30|
3386|Potion of Poison Cleansing|35|
3387|Limited Invulnerability Potion|30|
3388|Lesser Troll's Blood Elixir|40|
3389|Elixir of Lesser Defense|40|
3390|Elixir of Lesser Agility|35|
3391|Elixir of Ogre Strength|20|
3393|Recipe: Minor Magic Resistance Potion|250|
3394|Recipe: Potion of Poison Cleansing|250|
3395|Recipe: Limited Invulnerability Potion|250|
3396|Recipe: Elixir of Lesser Agility|250|
3404|Buzzard Wing|181|
3466|Strong Flux|500|2000
3469|Copper Chain Boots|49|
3470|Rough Grinding Stone|5|
3471|Copper Chain Vest|142|
3472|Runed Copper Gauntlets|71|
3473|Runed Copper Pants|299|
3474|Gemmed Copper Gauntlets|216|
3478|Coarse Grinding Stone|10|
3480|Rough Bronze Shoulders|532|
3481|Silvered Bronze Shoulders|916|
3482|Silvered Bronze Boots|918|
3483|Silvered Bronze Gauntlets|965|
3484|Green Iron Boots|1767|
3485|Green Iron Gauntlets|1295|
3486|Heavy Grinding Stone|100|
3487|Heavy Copper Broadsword|1135|
3488|Copper Battle Axe|480|
3489|Thick War Axe|715|
3490|Deadly Bronze Poniard|2044|
3491|Heavy Bronze Mace|2741|
3492|Mighty Iron Hammer|4552|
3530|Wool Bandage|28|
3531|Heavy Wool Bandage|57|
3575|Iron Bar|200|
3576|Tin Bar|35|
3577|Gold Bar|600|
3608|Plans: Mighty Iron Hammer|500|
3609|Plans: Copper Chain Vest|25|
3610|Plans: Gemmed Copper Gauntlets|50|
3611|Plans: Green Iron Boots|500|
3612|Plans: Green Iron Gauntlets|500|
3662|Crocolisk Steak|25|
3663|Murloc Fin Soup|125|
3664|Crocolisk Gumbo|100|
3665|Curiously Tasty Omelet|150|
3666|Gooey Spider Cake|100|
3667|Tender Crocolisk Meat|25|
3678|Recipe: Crocolisk Steak|100|
3679|Recipe: Blood Sausage|100|
3680|Recipe: Murloc Fin Soup|400|
3681|Recipe: Crocolisk Gumbo|400|
3682|Recipe: Curiously Tasty Omelet|400|
3683|Recipe: Gooey Spider Cake|400|
3685|Raptor Egg|71|
3712|Turtle Meat|87|
3713|Soothing Spices|40|160
3719|Hillman's Cloak|1027|
3726|Big Bear Steak|125|
3727|Hot Lion Chops|125|
3728|Tasty Lion Steak|300|
3729|Soothing Turtle Bisque|300|
3730|Big Bear Meat|45|
3731|Lion Meat|55|
3734|Recipe: Big Bear Steak|400|1600
3735|Recipe: Hot Lion Chops|450|
3736|Recipe: Tasty Lion Steak|500|
3737|Recipe: Soothing Turtle Bisque|550|
3818|Fadeleaf|125|
3819|Wintersbite|100|
3820|Stranglekelp|100|
3821|Goldthorn|150|
3823|Lesser Invisibility Potion|100|
3824|Shadow Oil|150|
3825|Elixir of Lesser Fortitude|110|
3826|Troll's Blood Elixir|105|
3827|Mana Potion|120|
3828|Draught of Detect Lesser Invisibility|150|
3829|Frost Oil|150|
3830|Recipe: Elixir of Lesser Fortitude|500|
3831|Recipe: Troll's Blood Elixir|550|
3832|Recipe: Elixir of Detect Lesser Invisibility|550|
3835|Green Iron Bracers|1106|
3836|Green Iron Helm|3053|
3837|Golden Scale Coif|3084|
3840|Green Iron Shoulders|2571|
3841|Golden Scale Shoulders|3106|
3842|Green Iron Leggings|2906|
3843|Golden Scale Leggings|3882|
3844|Green Iron Hauberk|5658|
3845|Golden Scale Cuirass|6558|
3846|Polished Steel Boots|3937|
3847|Golden Scale Boots|4977|
3848|Big Bronze Knife|915|
3849|Hardened Iron Shortsword|5468|
3850|Jade Serpentblade|7304|
3851|Solid Iron Maul|6258|
3852|Golden Iron Destroyer|8360|
3853|Moonsteel Broadsword|8615|
3854|Frost Tiger Blade|8860|
3855|Massive Iron Axe|11248|
3856|Shadow Crescent Axe|10386|
3857|Coal|125|500
3858|Mithril Ore|250|
3859|Steel Bar|60|
3860|Mithril Bar|400|
3864|Citrine|800|
3866|Plans: Jade Serpentblade|1000|
3867|Plans: Golden Iron Destroyer|950|
3868|Plans: Frost Tiger Blade|1250|
3869|Plans: Shadow Crescent Axe|1250|
3870|Plans: Green Iron Shoulders|750|
3871|Plans: Golden Scale Shoulders|850|
3872|Plans: Golden Scale Leggings|800|
3873|Plans: Golden Scale Cuirass|1100|
3874|Plans: Polished Steel Boots|1100|
3875|Plans: Golden Scale Boots|1250|
3928|Superior Healing Potion|250|
4096|Coarse Gorilla Hair|608|
4231|Cured Light Hide|110|
4232|Medium Hide|125|
4233|Cured Medium Hide|200|
4234|Heavy Leather|150|
4235|Heavy Hide|200|
4236|Cured Heavy Hide|225|
4237|Handstitched Leather Belt|34|
4238|Linen Bag|200|
4239|Embossed Leather Gloves|71|
4240|Woolen Bag|300|
4241|Green Woolen Bag|450|
4242|Embossed Leather Pants|347|
4243|Fine Leather Tunic|461|
4244|Hillman's Leather Vest|723|
4245|Small Silk Pack|2000|
4246|Fine Leather Belt|125|
4247|Hillman's Leather Gloves|1049|
4248|Dark Leather Gloves|791|
4249|Dark Leather Belt|703|
4250|Hillman's Belt|705|
4251|Hillman's Shoulders|659|
4252|Dark Leather Shoulders|1457|
4253|Toughened Leather Gloves|962|
4254|Barbaric Gloves|1071|
4255|Green Leather Armor|2366|
4256|Guardian Armor|3477|
4257|Green Leather Belt|1311|
4258|Guardian Belt|1592|
4259|Green Leather Bracers|1934|
4260|Guardian Leather Bracers|2559|
4262|Gem-studded Leather Belt|2652|
4264|Barbaric Belt|2804|
4265|Heavy Armor Kit|650|
4289|Salt|12|50
4291|Silken Thread|125|500
4292|Pattern: Green Woolen Bag|200|
4293|Pattern: Hillman's Leather Vest|162|
4294|Pattern: Hillman's Belt|400|
4295|Pattern: Double-stitched Leather Gloves OLD|375|
4296|Pattern: Dark Leather Shoulders|525|
4297|Pattern: Barbaric Gloves|500|
4298|Pattern: Guardian Belt|162|
4299|Pattern: Guardian Armor|500|
4300|Pattern: Guardian Leather Bracers|700|
4301|Pattern: Barbaric Belt|875|
4304|Thick Leather|300|
4305|Bolt of Silk Cloth|600|
4306|Silk Cloth|150|
4307|Heavy Linen Gloves|29|
4308|Green Linen Bracers|45|
4309|Handstitched Linen Britches|226|
4310|Heavy Woolen Gloves|180|
4311|Heavy Woolen Cloak|475|
4312|Soft-soled Linen Boots|237|
4313|Red Woolen Boots|416|
4314|Double-Stitched Woolen Shoulders|331|
4315|Reinforced Woolen Shoulders|425|
4316|Heavy Woolen Pants|743|
4317|Phoenix Pants|1076|
4318|Gloves of Meditation|610|
4319|Azure Silk Gloves|815|
4320|Spidersilk Boots|979|
4321|Spider Silk Slippers|1120|
4322|Enchanter's Cowl|1810|
4323|Shadow Hood|1999|
4324|Azure Silk Vest|1874|
4325|Boots of the Enchanter|2272|
4326|Long Silken Cloak|2496|
4327|Icy Cloak|3788|
4328|Spider Belt|1524|
4329|Star Belt|2120|
4330|Stylish Red Shirt|250|
4331|Phoenix Gloves|526|
4332|Bright Yellow Shirt|500|
4333|Dark Silk Shirt|1200|
4334|Formal White Shirt|550|
4335|Rich Purple Silk Shirt|1500|
4336|Black Swashbuckler's Shirt|1500|
4337|Thick Spider's Silk|750|
4338|Mageweave Cloth|250|
4339|Bolt of Mageweave|1250|
4340|Gray Dye|87|350
4341|Yellow Dye|125|500
4342|Purple Dye|625|2500
4343|Brown Linen Pants|60|
4344|Brown Linen Shirt|11|
4345|Pattern: Red Woolen Boots|100|
4346|Pattern: Heavy Woolen Cloak|100|
4347|Pattern: Reinforced Woolen Shoulders|150|
4348|Pattern: Phoenix Gloves|175|
4349|Pattern: Phoenix Pants|175|
4350|Pattern: Spider Silk Slippers|200|
4351|Pattern: Shadow Hood|225|
4352|Pattern: Boots of the Enchanter|275|
4353|Pattern: Spider Belt|300|
4354|Pattern: Rich Purple Silk Shirt|350|
4355|Pattern: Icy Cloak|375|
4356|Pattern: Star Belt|375|
4357|Rough Blasting Powder|4|
4358|Rough Dynamite|30|
4359|Handful of Copper Bolts|12|
4360|Rough Copper Bomb|60|
4361|Copper Tube|120|
4362|Rough Boomstick|187|
4363|Copper Modulator|50|
4364|Coarse Blasting Powder|12|
4365|Coarse Dynamite|75|
4366|Target Dummy|75|
4367|Small Seaforium Charge|150|
4368|Flying Tiger Goggles|408|
4369|Deadly Blunderbuss|790|
4370|Large Copper Bomb|175|
4371|Bronze Tube|200|
4372|Lovingly Crafted Boomstick|1800|
4373|Shadow Goggles|722|
4374|Small Bronze Bomb|200|
4375|Whirring Bronze Gizmo|115|
4376|Flame Deflector|200|
4377|Heavy Blasting Powder|150|
4378|Heavy Dynamite|350|
4379|Silver-plated Shotgun|2357|
4380|Big Bronze Bomb|500|
4381|Minor Recombobulator|600|
4382|Bronze Framework|600|
4383|Moonsight Rifle|3183|
4384|Explosive Sheep|1000|
4385|Green Tinted Goggles|1410|
4386|Ice Deflector|175|
4387|Iron Strut|400|
4388|Discombobulator Ray|1000|
4389|Gyrochronatom|750|
4390|Iron Grenade|125|
4391|Compact Harvest Reaper Kit|4000|
4392|Advanced Target Dummy|2500|
4393|Craftsman's Monocle|2632|
4394|Big Iron Bomb|750|
4395|Goblin Land Mine|1600|
4396|Mechanical Dragonling|6000|
4397|Gnomish Cloaking Device|5000|
4398|Large Seaforium Charge|900|
4399|Wooden Stock|50|200
4400|Heavy Stock|500|2000
4401|Mechanical Squirrel Box|100|
4402|Small Flame Sac|250|
4403|Portable Bronze Mortar|2000|
4404|Silver Contact|25|
4405|Crude Scope|125|
4406|Standard Scope|600|
4407|Accurate Scope|1200|
4408|Schematic: Mechanical Squirrel|162|
4409|Schematic: Small Seaforium Charge|200|
4410|Schematic: Shadow Goggles|250|
4411|Schematic: Flame Deflector|275|
4412|Schematic: Moonsight Rifle|375|
4413|Schematic: Discombobulator Ray|450|
4414|Schematic: Portable Bronze Mortar|462|
4415|Schematic: Craftsman's Monocle|550|
4416|Schematic: Goblin Land Mine|600|
4417|Schematic: Large Seaforium Charge|675|
4455|Raptor Hide Harness|3096|
4456|Raptor Hide Belt|1553|
4457|Barbecued Buzzard Wing|300|
4461|Raptor Hide|208|
4470|Simple Wood|9|38
4536|Shiny Red Apple|1|5
4589|Long Elegant Feather|530|
4592|Longjaw Mud Snapper|1|
4593|Bristle Whisker Catfish|4|
4594|Rockscale Cod|6|
4596|Minor Discolored Healing Potion|25|
4597|Recipe: Minor Discolored Healing Potion|250|
4603|Raw Spotted Yellowtail|4|
4605|Red-speckled Mushroom|6|25
4609|Recipe: Barbecued Buzzard Wing|250|1000
4611|Blue Pearl|50|
4623|Lesser Stoneshield Potion|375|
4624|Recipe: Lesser Stoneshield Potion|550|
4625|Firebloom|250|
4655|Giant Clam Meat|71|
4852|Flash Bomb|300|
5051|Dig Rat|1|
5081|Kodo Hide Bag|250|
5082|Thin Kodo Leather|25|
5083|Pattern: Kodo Hide Bag|50|
5095|Rainbow Fin Albacore|3|
5116|Long Tail Feather|303|
5373|Lucky Charm|72|
5465|Small Spider Leg|3|
5466|Scorpid Stinger|8|
5467|Kodo Meat|7|
5468|Soft Frenzy Flesh|12|
5469|Strider Meat|9|
5470|Thunder Lizard Tail|28|
5471|Stag Meat|30|
5472|Kaldorei Spider Kabob|10|
5473|Scorpid Surprise|10|
5474|Roasted Kodo Meat|9|
5476|Fillet of Frenzy|3|
5477|Strider Stew|18|
5478|Dig Rat Stew|70|
5479|Crispy Lizard Tail|125|
5480|Lean Venison|95|
5482|Recipe: Kaldorei Spider Kabob|10|
5483|Recipe: Scorpid Surprise|35|
5484|Recipe: Roasted Kodo Meat|60|
5485|Recipe: Fillet of Frenzy|100|400
5486|Recipe: Strider Stew|110|
5487|Recipe: Dig Rat Stew|200|
5488|Recipe: Crispy Lizard Tail|100|
5489|Recipe: Lean Venison|300|1200
5498|Small Lustrous Pearl|200|
5500|Iridescent Pearl|750|
5503|Clam Meat|16|
5504|Tangy Clam Meat|22|
5507|Ornate Spyglass|600|
5525|Boiled Clams|20|
5526|Clam Chowder|75|
5527|Goblin Deviled Clams|95|
5528|Recipe: Clam Chowder|200|
5540|Pearl-handled Dagger|2107|
5541|Iridescent Hammer|3693|
5542|Pearl-clasped Cloak|370|
5543|Plans: Iridescent Hammer|450|
5578|Plans: Silvered Bronze Breastplate|300|
5631|Rage Potion|30|
5633|Great Rage Potion|150|
5634|Free Action Potion|75|
5635|Sharp Claw|45|
5637|Large Fang|75|
5640|Recipe: Rage Potion|25|
5642|Recipe: Free Action Potion|450|1800
5643|Recipe: Great Rage Potion|500|
5739|Barbaric Harness|2738|
5762|Red Linen Bag|250|
5763|Red Woolen Bag|700|
5764|Green Silk Pack|3000|
5765|Black Silk Pack|4000|
5766|Lesser Wizard's Robe|1338|
5770|Robes of Arcana|1807|
5771|Pattern: Red Linen Bag|50|200
5772|Pattern: Red Woolen Bag|125|500
5773|Pattern: Robes of Arcana|250|
5774|Pattern: Green Silk Pack|275|
5775|Pattern: Black Silk Pack|350|
5780|Murloc Scale Belt|260|
5781|Murloc Scale Breastplate|601|
5782|Thick Murloc Armor|3211|
5783|Murloc Scale Bracers|2316|
5784|Slimy Murloc Scale|75|
5785|Thick Murloc Scale|500|
5786|Pattern: Murloc Scale Belt|137|550
5787|Pattern: Murloc Scale Breastplate|150|600
5788|Pattern: Thick Murloc Armor|162|650
5789|Pattern: Murloc Scale Bracers|700|
5957|Handstitched Leather Vest|40|
5958|Fine Leather Pants|829|
5961|Dark Leather Pants|1089|
5962|Guardian Pants|2794|
5963|Barbaric Leggings|3151|
5964|Barbaric Shoulders|2609|
5965|Guardian Cloak|2536|
5966|Guardian Gloves|1374|
5972|Pattern: Fine Leather Pants|375|
5973|Pattern: Barbaric Leggings|162|650
5996|Draught of Water Breathing|95|
5997|Elixir of Minor Defense|5|
6037|Truesilver Bar|1250|
6038|Giant Clam Scorcho|312|
6039|Recipe: Giant Clam Scorcho|1250|5000
6040|Golden Scale Bracers|1315|
6041|Steel Weapon Chain|1500|
6042|Iron Shield Spike|250|
6043|Iron Counterweight|500|
6044|Plans: Iron Shield Spike|450|
6045|Plans: Iron Counterweight|650|
6046|Plans: Steel Weapon Chain|950|
6047|Plans: Golden Scale Coif|1100|
6048|Shadow Protection Potion|100|
6049|Fire Protection Potion|170|
6050|Frost Protection Potion|300|
6051|Holy Protection Potion|62|
6052|Nature Protection Potion|300|
6053|Recipe: Holy Protection Potion|200|800
6054|Recipe: Shadow Protection Potion|225|900
6055|Recipe: Fire Protection Potion|375|1500
6056|Recipe: Frost Protection Potion|500|2000
6057|Recipe: Nature Protection Potion|500|2000
6068|Recipe: Shadow Oil|375|1500
6149|Greater Mana Potion|120|
6211|Recipe: Elixir of Ogre's Strength|450|
6214|Heavy Copper Maul|466|
6217|Copper Rod|24|124
6218|Runed Copper Rod|24|
6219|Arclight Spanner|144|
6238|Brown Linen Robe|98|
6239|Red Linen Vest|160|
6240|Blue Linen Vest|161|
6241|White Linen Robe|99|
6242|Blue Linen Robe|243|
6243|Green Woolen Robe|445|
6260|Blue Dye|12|50
6261|Orange Dye|250|1000
6263|Blue Overalls|589|
6264|Greater Adept's Robe|884|
6270|Pattern: Blue Linen Vest|50|200
6271|Pattern: Red Linen Vest|50|
6272|Pattern: Blue Linen Robe|75|
6274|Pattern: Blue Overalls|100|400
6275|Pattern: Greater Adept's Robe|200|800
6289|Raw Longjaw Mud Snapper|1|
6290|Brilliant Smallfish|1|
6291|Raw Brilliant Smallfish|1|
6303|Raw Slitherskin Mackerel|1|
6308|Raw Bristle Whisker Catfish|2|
6316|Loch Frenzy Delight|3|
6317|Raw Loch Frenzy|2|
6325|Recipe: Brilliant Smallfish|10|40
6326|Recipe: Slitherskin Mackerel|10|
6328|Recipe: Longjaw Mud Snapper|100|400
6329|Recipe: Loch Frenzy Delight|100|
6330|Recipe: Bristle Whisker Catfish|300|1200
6338|Silver Rod|125|
6339|Runed Silver Rod|24|
6342|Formula: Enchant Chest - Minor Intellect|75|300
6344|Formula: Enchant Bracer - Minor Spirit|100|
6345|Formula: Imbue Cloak - Protection|100|
6346|Formula: Enchant Chest - Lesser Intellect|100|
6347|Formula: Enchant Bracer - Minor Strength|100|
6348|Formula: Enchant Weapon - Minor Beastslayer|125|
6349|Formula: Enchant 2H Weapon - Lesser Intellect|125|500
6350|Rough Bronze Boots|295|
6358|Oily Blackmouth|4|
6359|Firefin Snapper|5|
6361|Raw Rainbow Fin Albacore|2|
6362|Raw Rockscale Cod|4|
6368|Recipe: Rainbow Fin Albacore|100|400
6369|Recipe: Rockscale Cod|550|2200
6370|Blackmouth Oil|10|
6371|Fire Oil|12|
6372|Swim Speed Potion|35|
6373|Elixir of Fire Power|35|
6375|Formula: Enchant Bracer - Lesser Spirit|250|
6376|Formula: Enchant Boots - Minor Stamina|250|
6377|Formula: Enchant Boots - Minor Agility|250|1000
6384|Stylish Blue Shirt|250|
6385|Stylish Green Shirt|250|
6390|Pattern: Stylish Blue Shirt|150|
6391|Pattern: Stylish Green Shirt|150|
6401|Pattern: Dark Silk Shirt|275|
6450|Silk Bandage|200|
6451|Heavy Silk Bandage|400|
6452|Anti-Venom|28|
6453|Strong Anti-Venom|62|
6454|Manual: Strong Anti-Venom|225|
6466|Deviate Scale Cloak|413|
6467|Deviate Scale Gloves|420|
6468|Deviate Scale Belt|658|
6470|Deviate Scale|20|
6471|Perfect Deviate Scale|500|
6474|Pattern: Deviate Scale Cloak|137|
6475|Pattern: Deviate Scale Gloves|375|
6476|Pattern: Deviate Scale Belt|500|
6522|Deviate Fish|4|
6530|Nightcrawlers|25|100
6533|Aquadynamic Fish Attractor|62|
6657|Savory Deviate Delight|5|
6661|Recipe: Savory Deviate Delight|115|
6662|Elixir of Giant Growth|95|
6663|Recipe: Elixir of Giant Growth|150|
6672|Schematic: Flash Bomb|500|
6709|Moonglow Vest|545|
6710|Pattern: Moonglow Vest|137|
6712|Practice Lock|12|
6714|Ez-Thro Dynamite|75|
6716|Schematic: EZ-Thro Dynamite|200|
6730|Ironforge Chain|298|
6731|Ironforge Breastplate|690|
6733|Ironforge Gauntlets|1145|
6735|Plans: Ironforge Breastplate|150|
6786|Simple Dress|59|
6787|White Woolen Dress|466|
6795|White Swashbuckler's Shirt|500|
6796|Red Swashbuckler's Shirt|750|
6887|Spotted Yellowtail|5|
6888|Herb Baked Egg|10|
6889|Small Egg|4|
6890|Smoked Bear Meat|6|
6892|Recipe: Smoked Bear Meat|62|
7026|Linen Belt|22|
7027|Boots of Darkness|1125|
7046|Azure Silk Pants|1494|
7047|Hands of Darkness|824|
7048|Azure Silk Hood|745|
7049|Truefaith Gloves|914|
7050|Silk Headband|999|
7051|Earthen Vest|2696|
7052|Azure Silk Belt|1488|
7053|Azure Silk Cloak|2240|
7054|Robe of Power|4700|
7055|Crimson Silk Belt|1503|
7056|Crimson Silk Cloak|2314|
7057|Green Silken Shoulders|2323|
7058|Crimson Silk Vest|2052|
7059|Crimson Silk Shoulders|2781|
7060|Azure Shoulders|2791|
7061|Earthen Silk Belt|2017|
7062|Crimson Silk Pantaloons|2430|
7063|Crimson Silk Robe|4741|
7064|Crimson Silk Gloves|2569|
7065|Green Silk Armor|2398|
7067|Elemental Earth|400|
7068|Elemental Fire|400|
7069|Elemental Air|400|
7070|Elemental Water|400|
7071|Iron Buckle|100|
7072|Naga Scale|150|
7075|Core of Earth|400|
7076|Essence of Earth|400|
7077|Heart of Fire|400|
7078|Essence of Fire|400|
7079|Globe of Water|400|
7080|Essence of Water|400|
7081|Breath of Wind|400|
7082|Essence of Air|400|
7084|Pattern: Crimson Silk Shoulders|350|
7085|Pattern: Azure Shoulders|350|
7086|Pattern: Earthen Silk Belt|375|
7087|Pattern: Crimson Silk Cloak|300|
7088|Pattern: Crimson Silk Robe|1250|
7089|Pattern: Azure Silk Cloak|375|
7090|Pattern: Green Silk Armor|250|
7091|Pattern: Truefaith Gloves|250|
7092|Pattern: Hands of Darkness|250|
7114|Pattern: Azure Silk Gloves|250|
7148|Goblin Jumper Cables|21|
7166|Copper Dagger|194|
7189|Goblin Rocket Boots|4712|
7191|Fused Wiring|0|
7192|Schematic: Goblin Rocket Boots|300|
7276|Handstitched Leather Cloak|34|
7277|Handstitched Leather Bracers|28|
7278|Light Leather Quiver|25|
7279|Small Leather Ammo Pouch|25|
7280|Rugged Leather Pants|162|
7281|Light Leather Bracers|84|
7282|Light Leather Pants|599|
7283|Black Whelp Cloak|519|
7284|Red Whelp Gloves|586|
7285|Nimble Leather Gloves|588|
7286|Black Whelp Scale|25|
7287|Red Whelp Scale|100|
7288|Pattern: Rugged Leather Pants|125|
7289|Pattern: Black Whelp Cloak|162|
7290|Pattern: Red Whelp Gloves|400|
7348|Fletcher's Gloves|690|
7349|Herbalist's Gloves|861|
7352|Earthen Leather Shoulders|1306|
7358|Pilferer's Gloves|885|
7359|Heavy Earthen Gloves|978|
7360|Pattern: Dark Leather Gloves|400|
7361|Pattern: Herbalist's Gloves|450|
7362|Pattern: Earthen Leather Shoulders|500|2000
7363|Pattern: Pilferer's Gloves|525|
7364|Pattern: Heavy Earthen Gloves|550|
7371|Heavy Quiver|500|2000
7372|Heavy Leather Ammo Pouch|500|
7373|Dusky Leather Leggings|3097|
7374|Dusky Leather Armor|3760|
7375|Green Whelp Armor|3773|
7377|Frost Leather Cloak|2269|
7378|Dusky Bracers|2146|
7386|Green Whelp Bracers|2387|
7387|Dusky Belt|2587|
7390|Dusky Boots|4237|
7391|Swift Boots|4253|
7392|Green Whelp Scale|200|
7428|Shadowcat Hide|250|
7449|Pattern: Dusky Leather Leggings|625|
7450|Pattern: Green Whelp Armor|500|
7451|Pattern: Green Whelp Bracers|700|
7452|Pattern: Dusky Boots|875|
7453|Pattern: Swift Boots|875|
7506|Gnomish Universal Remote|500|
7560|Schematic: Gnomish Universal Remote|300|1200
7561|Schematic: Goblin Jumper Cables|500|
7613|Pattern: Green Leather Armor|500|
7676|Thistle Tea|30|
7678|Recipe: Thistle Tea|50|
7742|Schematic: Gnomish Cloaking Device|600|
7909|Aquamarine|1000|
7910|Star Ruby|5000|
7911|Truesilver Ore|500|
7912|Solid Stone|100|
7913|Barbaric Iron Shoulders|2500|
7914|Barbaric Iron Breastplate|3330|
7915|Barbaric Iron Helm|3337|
7916|Barbaric Iron Boots|3700|
7917|Barbaric Iron Gloves|2711|
7918|Heavy Mithril Shoulder|3701|
7919|Heavy Mithril Gauntlet|2476|
7920|Mithril Plate Pants|8053|
7921|Heavy Mithril Pants|5387|
7922|Steel Plate Helm|1944|
7924|Mithril Plate Bracers|4103|
7925|Mithril Plate Gloves|4447|
7926|Ornate Mithril Pants|5952|
7927|Ornate Mithril Gloves|2987|
7928|Ornate Mithril Shoulders|4857|
7929|Orcish War Leggings|7739|
7930|Heavy Mithril Breastplate|7045|
7931|Mithril Coif|7955|
7932|Mithril Plate Shoulders|8661|
7933|Heavy Mithril Boots|5769|
7934|Heavy Mithril Helm|5790|
7935|Ornate Mithril Breastplate|8368|
7936|Ornate Mithril Boots|6739|
7937|Ornate Mithril Helm|6763|
7938|Truesilver Gauntlets|4028|
7939|Truesilver Breastplate|10899|
7941|Heavy Mithril Axe|12520|
7942|Blue Glittering Axe|14659|
7943|Wicked Mithril Blade|15891|
7944|Dazzling Mithril Rapier|14671|
7945|Big Black Mace|17291|
7946|Runed Mithril Hammer|14460|
7947|Ebon Shiv|24892|
7954|The Shatterer|23159|
7955|Copper Claymore|241|
7956|Bronze Warhammer|1544|
7957|Bronze Greatsword|2205|
7958|Bronze Battle Axe|2435|
7959|Blight|33857|
7960|Truesilver Champion|38548|
7961|Phantom Blade|25508|
7963|Steel Breastplate|5615|
7964|Solid Sharpening Stone|40|
7965|Solid Weightstone|40|
7966|Solid Grinding Stone|200|
7967|Mithril Shield Spike|250|
7969|Mithril Spurs|250|
7971|Black Pearl|1000|
7972|Ichor of Undeath|400|
7974|Zesty Clam Meat|50|
7975|Plans: Heavy Mithril Pants|1500|
7976|Plans: Mithril Shield Spike|2000|
7978|Plans: Barbaric Iron Shoulders|750|
7979|Plans: Barbaric Iron Breastplate|750|
7980|Plans: Barbaric Iron Helm|850|
7981|Plans: Barbaric Iron Boots|1100|
7982|Plans: Barbaric Iron Gloves|1100|
7983|Plans: Ornate Mithril Pants|2000|
7984|Plans: Ornate Mithril Gloves|2000|
7985|Plans: Ornate Mithril Shoulders|2000|
7989|Plans: Mithril Spurs|2500|
7990|Plans: Heavy Mithril Helm|2500|
7991|Plans: Mithril Plate Shoulders|2500|
7992|Plans: Blue Glittering Axe|2000|
7993|Plans: Dazzling Mithril Rapier|2500|
7994|Plans: Orcish War Leggings|100|
7995|Plans: Mithril Plate Bracers|1500|
8028|Plans: Runed Mithril Hammer|2500|
8029|Plans: Wicked Mithril Blade|2000|
8030|Plans: Ebon Shiv|2500|
8067|Crafted Light Shot|0|
8068|Crafted Heavy Shot|0|
8069|Crafted Solid Shot|0|
8146|Wicked Claw|500|
8150|Deeprock Salt|250|
8151|Flask of Mojo|250|
8152|Flask of Big Mojo|500|
8153|Wildvine|5|
8154|Scorpid Scale|250|
8165|Worn Dragonscale|500|
8167|Turtle Scale|100|
8168|Jet Black Feather|100|
8169|Thick Hide|500|
8170|Rugged Leather|500|
8171|Rugged Hide|500|
8172|Cured Thick Hide|500|
8173|Thick Armor Kit|1000|
8174|Comfortable Leather Hat|4131|
8175|Nightscape Tunic|3881|
8176|Nightscape Headband|2922|
8185|Turtle Scale Leggings|10952|
8187|Turtle Scale Gloves|3477|
8189|Turtle Scale Breastplate|7567|
8191|Turtle Scale Helm|7780|
8192|Nightscape Shoulders|4782|
8193|Nightscape Pants|8708|
8195|Nightscape Cloak|5263|
8197|Nightscape Boots|7158|
8198|Turtle Scale Bracers|4013|
8200|Big Voodoo Robe|7275|
8201|Big Voodoo Mask|5350|
8202|Big Voodoo Pants|9022|
8203|Tough Scorpid Breastplate|8628|
8204|Tough Scorpid Gloves|4676|
8205|Tough Scorpid Bracers|4346|
8206|Tough Scorpid Leggings|12704|
8207|Tough Scorpid Shoulders|8978|
8208|Tough Scorpid Helm|10272|
8209|Tough Scorpid Boots|8375|
8210|Wild Leather Shoulders|5537|
8211|Wild Leather Vest|8002|
8212|Wild Leather Leggings|11585|
8213|Wild Leather Boots|8150|
8214|Wild Leather Helmet|6230|
8215|Wild Leather Cloak|9017|
8216|Big Voodoo Cloak|6323|
8217|Quickdraw Quiver|1000|
8218|Thick Leather Ammo Pouch|1000|
8343|Heavy Silken Thread|500|2000
8345|Wolfshead Helm|7421|
8346|Gauntlets of the Sea|5363|
8347|Dragonscale Gauntlets|5979|
8348|Helm of Fire|10819|
8349|Feathered Breastplate|14478|
8364|Mithril Head Trout|6|
8365|Raw Mithril Head Trout|4|
8367|Dragonscale Breastplate|18455|
8368|Thick Wolfhide|1000|
8384|Pattern: Comfortable Leather Hat|875|
8385|Pattern: Turtle Scale Gloves|875|
8386|Pattern: Big Voodoo Robe|1000|
8387|Pattern: Big Voodoo Mask|1000|
8388|Pattern: Nightscape Cloak|1250|
8389|Pattern: Big Voodoo Pants|1250|
8390|Pattern: Big Voodoo Cloak|1250|
8395|Pattern: Tough Scorpid Breastplate|1000|
8397|Pattern: Tough Scorpid Bracers|1000|
8398|Pattern: Tough Scorpid Gloves|1125|
8399|Pattern: Tough Scorpid Boots|1250|
8400|Pattern: Tough Scorpid Shoulders|1250|
8401|Pattern: Tough Scorpid Leggings|1375|
8402|Pattern: Tough Scorpid Helm|1375|
8403|Pattern: Wild Leather Shoulders|0|
8404|Pattern: Wild Leather Vest|0|
8405|Pattern: Wild Leather Helmet|0|
8406|Pattern: Wild Leather Boots|0|
8407|Pattern: Wild Leather Leggings|0|
8408|Pattern: Wild Leather Cloak|0|
8409|Pattern: Nightscape Shoulders|1000|
8544|Mageweave Bandage|400|
8545|Heavy Mageweave Bandage|600|
8766|Morning Glory Dew|200|800
8827|Draught of Water Walking|125|
8831|Purple Lotus|300|
8836|Arthas' Tears|95|
8838|Sungrass|60|
8839|Blindweed|375|
8845|Ghost Mushroom|375|
8846|Gromsblood|250|
8925|Crystal Vial|125|500
8949|Elixir of Agility|200|
8951|Elixir of Defense|200|
8956|Oil of Immolation|200|
8957|Spinefin Halibut|200|
8959|Raw Spinefin Halibut|160|
9030|Restorative Potion|200|
9036|Magic Resistance Potion|20|
9060|Inlaid Mithril Cylinder|1000|
9061|Goblin Rocket Fuel|250|
9088|Gift of Arthas|250|
9144|Wildvine Potion|250|
9149|Philosopher's Stone|250|
9154|Draught of Detect Undead|300|
9155|Arcane Elixir|400|
9172|Invisibility Potion|500|
9179|Elixir of Greater Intellect|1000|
9187|Elixir of Greater Agility|600|
9197|Draught of Dream Vision|600|
9206|Elixir of Greater Strength|700|
9210|Ghost Dye|750|
9224|Potion of Demon Slaying|700|
9233|Draught of Detect Demon|500|
9260|Volatile Rum|400|
9262|Black Vitriol|1000|
9264|Elixir of Shadow Power|35|
9293|Recipe: Magic Resistance Potion|1250|
9294|Recipe: Wildvine Potion|2000|
9295|Recipe: Invisibility Potion|2000|
9296|Recipe: Gift of Arthas|2000|
9297|Recipe: Draught of Dream Vision|2500|
9298|Recipe: Elixir of Giants|2250|
9300|Recipe: Potion of Demon Slaying|2500|
9301|Recipe: Elixir of Shadow Power|2500|10000
9302|Recipe: Ghost Dye|2250|9000
9303|Recipe: Philosopher's Stone|2000|8000
9304|Recipe: Transmute Iron to Gold|2000|8000
9305|Recipe: Transmute Mithril to Truesilver|2000|8000
9312|Blue Firework|5|
9313|Green Firework|5|
9318|Red Firework|5|
9366|Golden Scale Gauntlets|3689|
9367|Plans: Golden Scale Gauntlets|1250|
9998|Black Mageweave Vest|4815|
9999|Black Mageweave Leggings|4832|
10001|Black Mageweave Robe|5257|
10002|Shadoweave Pants|5276|
10003|Black Mageweave Gloves|2859|
10004|Shadoweave Robe|5738|
10007|Red Mageweave Vest|5799|
10008|White Bandit Mask|3492|
10009|Red Mageweave Pants|5284|
10010|Stormcloth Pants|5729|
10011|Stormcloth Gloves|2875|
10018|Red Mageweave Gloves|3275|
10019|Dreamweave Gloves|3944|
10020|Stormcloth Vest|6597|
10021|Dreamweave Vest|7946|
10023|Shadoweave Gloves|3334|
10024|Black Mageweave Headband|5421|
10025|Shadoweave Mask|6790|
10026|Black Mageweave Boots|5459|
10027|Black Mageweave Shoulders|5479|
10028|Shadoweave Shoulders|5938|
10029|Red Mageweave Shoulders|5391|
10030|Admiral's Hat|6007|
10031|Shadoweave Boots|6030|
10032|Stormcloth Headband|6052|
10033|Red Mageweave Headband|6075|
10034|Tuxedo Shirt|2000|
10035|Tuxedo Pants|1735|
10036|Tuxedo Jacket|1741|
10038|Stormcloth Shoulders|6620|
10039|Stormcloth Boots|7110|
10040|White Wedding Dress|1767|
10041|Dreamweave Circlet|8593|
10042|Cindercloth Robe|6644|
10044|Cindercloth Boots|6765|
10045|Simple Linen Pants|23|
10046|Simple Linen Boots|32|
10047|Simple Kilt|164|
10048|Colorful Kilt|935|
10050|Mageweave Bag|2500|
10051|Red Mageweave Bag|2500|
10052|Orange Martial Shirt|1500|
10053|Simple Black Dress|4499|
10054|Lavender Mageweave Shirt|3000|
10055|Pink Mageweave Shirt|3000|
10056|Orange Mageweave Shirt|1500|
10284|Simple Flour|50|200
10285|Shadow Silk|1000|
10286|Heart of the Wild|400|
10290|Pink Dye|625|2500
10300|Pattern: Red Mageweave Vest|1250|
10301|Pattern: White Bandit Mask|1250|
10302|Pattern: Red Mageweave Pants|1250|
10308|Scroll of Intellect IV|112|
10311|Pattern: Orange Martial Shirt|750|
10312|Pattern: Red Mageweave Gloves|1500|
10314|Pattern: Lavender Mageweave Shirt|1000|
10315|Pattern: Red Mageweave Shoulders|1750|
10316|Pattern: Colorful Kilt|200|
10317|Pattern: Pink Mageweave Shirt|1000|
10318|Pattern: Admiral's Hat|1750|
10320|Pattern: Red Mageweave Headband|1750|
10321|Pattern: Tuxedo Shirt|1125|
10323|Pattern: Tuxedo Pants|1125|
10325|Pattern: White Wedding Dress|2500|10000
10326|Pattern: Tuxedo Jacket|1250|
10421|Rough Copper Vest|32|
10423|Silvered Bronze Leggings|2366|
10424|Plans: Silvered Bronze Leggings|750|
10463|Pattern: Shadoweave Mask|1750|
10498|Gyromatic Micro-Adjustor|16|
10499|Bright-Eye Goggles|2105|
10500|Fire Goggles|3478|
10501|Catseye Ultra Goggles|4398|
10502|Spellpower Goggles Xtreme|4088|
10503|Rose Colored Goggles|5169|
10504|Green Lens|7770|
10505|Solid Blasting Powder|250|
10506|Deepdive Helmet|5227|
10507|Solid Dynamite|350|
10508|Mithril Blunderbuss|8958|
10510|Mithril Heavy-bore Rifle|11369|
10512|Hi-Impact Mithril Slugs|2|
10513|Mithril Gyro-Shot|5|
10514|Mithril Frag Bomb|750|
10518|Parachute Cloak|4696|
10542|Goblin Mining Helmet|5255|
10543|Goblin Construction Helmet|3517|
10545|Gnomish Goggles|3929|
10546|Deadly Scope|1500|
10548|Sniper Scope|2500|
10558|Gold Power Core|250|
10559|Mithril Tube|750|
10560|Unstable Trigger|1000|
10561|Mithril Casing|1000|
10562|Hi-Explosive Bomb|750|
10576|Mithril Mechanical Dragonling|6000|
10577|Goblin Mortar|2000|
10579|Explosive Arrow|0|
10586|The Big One|750|
10587|Goblin Bomb Dispenser|1500|
10588|Goblin Rocket Helmet|5834|
10592|Catseye Draught|150|
10601|Schematic: Bright-Eye Goggles|500|
10602|Schematic: Deadly Scope|750|
10603|Schematic: Catseye Ultra Goggles|825|
10604|Schematic: Mithril Heavy-bore Rifle|825|
10605|Schematic: Spellpower Goggles Xtreme|875|
10606|Schematic: Parachute Cloak|875|
10607|Schematic: Deepdive Helmet|900|
10608|Schematic: Sniper Scope|950|
10609|Schematic: Mithril Mechanical Dragonling|1000|
10620|Thorium Ore|250|
10644|Recipe: Goblin Rocket Fuel|500|
10645|Gnomish Death Ray|750|
10646|Goblin Sapper Charge|500|
10647|Engineer's Ink|500|2000
10648|Blank Parchment|125|500
10713|Plans: Inlaid Mithril Cylinder|500|
10716|Gnomish Shrink Ray|750|
10719|Mobile Alarm|1500|
10720|Gnomish Net-o-Matic Projector|750|
10721|Gnomish Harm Prevention Belt|3317|
10724|Gnomish Rocket Boots|4697|
10725|Gnomish Battle Chicken|1500|
10726|Gnomish Mind Control Cap|5520|
10727|Goblin Dragon Gun|2000|
10728|Pattern: Black Swashbuckler's Shirt|375|
10841|Goldthorn Tea|85|
10858|Plans: Solid Iron Maul|750|3000
10938|Lesser Magic Essence|1|
10939|Greater Magic Essence|1|
10940|Strange Dust|1|
10978|Small Glimmering Shard|1|
10998|Lesser Astral Essence|1|
11038|Formula: Enchant 2H Weapon - Lesser Spirit|200|
11039|Formula: Enchant Cloak - Minor Agility|200|800
11040|Morrowgrain|1|
11081|Formula: Enchant Shield - Lesser Protection|200|
11082|Greater Astral Essence|1|
11083|Soul Dust|1|
11084|Large Glimmering Shard|1|
11098|Formula: Enchant Cloak - Lesser Shadow Resistance|500|
11101|Formula: Enchant Bracer - Lesser Strength|625|2500
11128|Golden Rod|500|
11130|Runed Golden Rod|500|
11134|Lesser Mystic Essence|1|
11135|Greater Mystic Essence|1|
11137|Vision Dust|1|
11138|Small Glowing Shard|1|
11139|Large Glowing Shard|1|
11144|Truesilver Rod|1000|
11145|Runed Truesilver Rod|1250|
11150|Formula: Enchant Gloves - Mining|750|
11151|Formula: Enchant Gloves - Herbalism|750|
11152|Formula: Enchant Gloves - Fishing|750|
11163|Formula: Enchant Bracer - Lesser Deflection|750|3000
11164|Formula: Enchant Weapon - Lesser Beastslayer|750|
11165|Formula: Enchant Weapon - Lesser Elemental Slayer|750|
11166|Formula: Enchant Gloves - Skinning|1000|
11167|Formula: Enchant Boots - Lesser Spirit|1000|
11168|Formula: Enchant Shield - Lesser Block|1000|
11174|Lesser Nether Essence|1|
11175|Greater Nether Essence|1|
11176|Dream Dust|1|
11177|Small Radiant Shard|1|
11178|Large Radiant Shard|1|
11184|Blue Power Crystal|0|
11185|Green Power Crystal|0|
11186|Red Power Crystal|0|
11188|Yellow Power Crystal|0|
11202|Formula: Enchant Shield - Stamina|1100|
11203|Formula: Enchant Gloves - Advanced Mining|1100|
11204|Formula: Enchant Bracer - Greater Spirit|1100|
11205|Formula: Enchant Gloves - Advanced Herbalism|1250|
11206|Formula: Enchant Cloak - Lesser Agility|1250|
11207|Formula: Enchant Weapon - Fiery Weapon|3000|
11208|Formula: Enchant Weapon - Demonslaying|1350|
11223|Formula: Enchant Bracer - Deflection|1450|
11224|Formula: Enchant Shield - Frost Resistance|1450|
11225|Formula: Enchant Bracer - Greater Stamina|1550|
11226|Formula: Enchant Gloves - Riding Skill|1550|
11287|Lesser Magic Wand|110|
11288|Greater Magic Wand|200|
11289|Lesser Mystic Wand|450|
11291|Star Wood|1125|4500
11370|Dark Iron Ore|500|
11371|Dark Iron Bar|600|
11382|Blood of the Mountain|750|
11590|Mechanical Repair Kit|250|
11604|Dark Iron Plate|19428|
11605|Dark Iron Shoulders|10776|
11606|Dark Iron Mail|19255|
11607|Dark Iron Sunderer|51225|
11608|Dark Iron Pulverizer|45760|
11610|Plans: Dark Iron Pulverizer|3000|
11611|Plans: Dark Iron Sunderer|3000|
11612|Plans: Dark Iron Plate|3000|
11614|Plans: Dark Iron Mail|3000|
11615|Plans: Dark Iron Shoulders|3000|
11754|Black Diamond|0|
11813|Formula: Smoking Heart of the Mountain|3000|
11825|Pet Bombling|2500|
11826|Lil' Smoky|2500|
11827|Schematic: Lil' Smoky|675|
11828|Schematic: Pet Bombling|675|
12037|Mystery Meat|87|
12162|Plans: Hardened Iron Shortsword|750|3000
12163|Plans: Moonsteel Broadsword|1100|4400
12164|Plans: Massive Iron Axe|1100|4400
12184|Raptor Flesh|87|
12190|Dreamless Sleep Potion|250|
12202|Tiger Meat|87|
12203|Red Wolf Meat|87|
12204|Heavy Kodo Meat|112|
12205|White Spider Meat|112|
12206|Tender Crab Meat|112|
12207|Giant Egg|150|
12208|Tender Wolf Meat|150|
12209|Lean Wolf Steak|95|
12210|Roast Raptor|300|
12212|Jungle Stew|300|
12213|Carrion Surprise|300|
12214|Mystery Stew|300|
12215|Heavy Kodo Stew|300|
12216|Spiced Chili Crab|300|
12217|Dragonbreath Chili|300|
12218|Monster Omelet|300|
12223|Meaty Bat Wing|4|
12224|Crispy Bat Wing|10|
12226|Recipe: Crispy Bat Wing|6|
12227|Recipe: Lean Wolf Steak|400|
12228|Recipe: Roast Raptor|1250|5000
12229|Recipe: Hot Wolf Ribs|1250|5000
12231|Recipe: Jungle Stew|750|3000
12232|Recipe: Carrion Surprise|1250|
12233|Recipe: Mystery Stew|750|3000
12239|Recipe: Dragonbreath Chili|1750|
12240|Recipe: Heavy Kodo Stew|1750|7000
12259|Glinting Steel Dagger|8072|
12260|Searing Golden Blade|8165|
12261|Plans: Searing Golden Blade|950|
12359|Thorium Bar|600|
12360|Arcanite Bar|5000|
12361|Blue Sapphire|7000|
12363|Arcane Crystal|2000|
12364|Huge Emerald|10000|
12365|Dense Stone|250|
12404|Dense Sharpening Stone|75|
12405|Thorium Armor|9239|
12406|Thorium Belt|4636|
12408|Thorium Bracers|4998|
12409|Thorium Boots|10336|
12410|Thorium Helm|10372|
12414|Thorium Leggings|17376|
12415|Radiant Breastplate|17003|
12416|Radiant Belt|7595|
12417|Radiant Circlet|17034|
12418|Radiant Gloves|10242|
12419|Radiant Boots|16421|
12420|Radiant Leggings|25330|
12422|Imperial Plate Chest|16204|
12424|Imperial Plate Belt|5533|
12425|Imperial Plate Bracers|6044|
12426|Imperial Plate Boots|12062|
12427|Imperial Plate Helm|12106|
12428|Imperial Plate Shoulders|8646|
12429|Imperial Plate Leggings|17923|
12607|Brilliant Chromatic Scale|8048|
12610|Runic Plate Shoulders|12247|
12611|Runic Plate Boots|12293|
12612|Runic Plate Helm|12956|
12613|Runic Breastplate|18205|
12614|Runic Plate Leggings|18272|
12618|Enchanted Thorium Breastplate|23972|
12619|Enchanted Thorium Leggings|24058|
12620|Enchanted Thorium Helm|17245|
12624|Wildthorn Mail|20642|
12625|Dawnbringer Shoulders|13080|
12631|Fiery Plate Gauntlets|8919|
12632|Storm Gauntlets|14099|
12633|Whitesoul Helm|14859|
12636|Helm of the Great Chief|24285|
12639|Stronghold Gauntlets|15271|
12640|Lionheart Helm|21894|
12641|Invulnerable Mail|43836|
12643|Dense Weightstone|75|
12644|Dense Grinding Stone|200|
12645|Thorium Shield Spike|500|
12655|Enchanted Thorium Bar|500|
12662|Demonic Rune|600|
12682|Plans: Thorium Armor|3000|
12683|Plans: Thorium Belt|3000|
12684|Plans: Thorium Bracers|3000|
12685|Plans: Radiant Belt|3000|
12687|Plans: Imperial Plate Shoulders|3000|
12688|Plans: Imperial Plate Belt|3000|
12689|Plans: Radiant Breastplate|3500|
12690|Plans: Imperial Plate Bracers|3000|
12691|Pattern: Wildthorn Mail|4000|
12692|Plans: Thorium Shield Spike|4000|
12693|Plans: Thorium Boots|5000|
12694|Plans: Thorium Helm|5000|
12695|Plans: Radiant Gloves|5000|
12696|Plans: Demon Forged Breastplate|5000|
12697|Plans: Radiant Boots|5500|
12698|Plans: Dawnbringer Shoulders|5500|
12699|Plans: Fiery Plate Gauntlets|5000|
12700|Plans: Imperial Plate Boots|6250|
12701|Plans: Imperial Plate Helm|6250|
12702|Plans: Radiant Circlet|6250|
12703|Pattern: Storm Gauntlets|10000|
12704|Plans: Thorium Leggings|7500|
12705|Plans: Imperial Plate Chest|7500|
12706|Plans: Runic Plate Shoulders|7500|
12707|Plans: Runic Plate Boots|7500|
12711|Plans: Whitesoul Helm|10000|
12713|Plans: Radiant Leggings|10000|
12714|Plans: Runic Plate Helm|10000|
12715|Plans: Imperial Plate Leggings|10000|
12716|Pattern: Helm of the Great Chief|15000|
12717|Plans: Lionheart Helm|15000|
12718|Plans: Runic Breastplate|15000|
12719|Plans: Runic Plate Leggings|15000|
12720|Plans: Stronghold Gauntlets|20000|
12725|Plans: Enchanted Thorium Helm|15000|
12726|Plans: Enchanted Thorium Leggings|15000|
12727|Plans: Enchanted Thorium Breastplate|15000|
12728|Pattern: Invulnerable Mail|20000|
12735|Frayed Abomination Stitching|0|
12753|Skin of Shadow|0|
12764|Thorium Greatsword|23534|
12769|Bleakwood Hew|46154|
12772|Inlaid Thorium Hammer|38871|
12773|Ornate Thorium Handaxe|33079|
12774|Dawn's Edge|36044|
12775|Huge Thorium Battleaxe|39949|
12776|Enchanted Battlehammer|48124|
12777|Blazing Rapier|38648|
12781|Serenity|42721|
12782|Corruption|56808|
12783|Heartseeker|58215|
12784|Arcanite Reaper|73036|
12790|Arcanite Champion|74619|
12792|Volcanic Hammer|39255|
12794|Masterwork Stormhammer|56304|
12795|Blood Talon|48821|
12796|Hammer of the Titans|70912|
12797|Frostguard|56943|
12798|Annihilator|57150|
12799|Large Opal|7000|
12800|Azerothian Diamond|10000|
12802|Darkspear|62625|
12803|Living Essence|500|
12804|Powerful Mojo|2000|
12808|Essence of Undeath|1000|
12809|Guardian Stone|10000|
12810|Enchanted Leather|500|
12811|Righteous Orb|20000|
12819|Plans: Ornate Thorium Handaxe|4000|
12821|Plans: Dawn's Edge|4000|
12823|Plans: Huge Thorium Battleaxe|5000|
12824|Plans: Enchanted Battlehammer|5000|
12825|Plans: Blazing Rapier|5000|
12827|Plans: Serenity|5000|
12828|Plans: Volcanic Hammer|5500|
12830|Plans: Corruption|5500|
12833|Plans: Hammer of the Titans|20000|
12834|Plans: Arcanite Champion|20000|
12835|Plans: Annihilator|20000|
12836|Plans: Frostguard|20000|
12837|Plans: Masterwork Stormhammer|20000|
12838|Plans: Arcanite Reaper|20000|
12839|Plans: Heartseeker|20000|
12938|Blood of Heroes|0|
12958|Recipe: Transmute Arcanite|12500|50000
13180|Stratholme Holy Water|0|
13287|Pattern: Raptor Hide Harness|625|
13288|Pattern: Raptor Hide Belt|625|
13308|Schematic: Ice Deflector|450|
13309|Schematic: Lovingly Crafted Boomstick|250|1000
13310|Schematic: Accurate Scope|500|2000
13311|Schematic: Mechanical Dragonling|2500|
13422|Stonescale Eel|10|
13423|Stonescale Oil|125|
13442|Mighty Rage Potion|500|
13443|Superior Mana Potion|400|
13444|Major Mana Potion|1500|
13445|Elixir of Greater Defense|500|
13446|Major Healing Potion|1000|
13447|Elixir of the Sages|1250|
13452|Elixir of the Mongoose|1250|
13453|Elixir of Brute Force|1250|
13454|Greater Arcane Elixir|750|
13455|Greater Stoneshield Potion|750|
13456|Greater Frost Protection Potion|750|
13457|Greater Fire Protection Potion|750|
13458|Greater Nature Protection Potion|750|
13459|Greater Shadow Protection Potion|100|
13460|Greater Holy Protection Potion|750|
13461|Greater Arcane Protection Potion|750|
13462|Purification Potion|750|
13463|Dreamfoil|100|
13464|Golden Sansam|100|
13465|Mountain Silversage|150|
13466|Plaguebloom|250|
13467|Icecap|250|
13468|Black Lotus|1000|
13476|Recipe: Mighty Rage Potion|3000|
13477|Recipe: Superior Mana Potion|3000|12000
13478|Recipe: Elixir of Superior Defense|3250|
13479|Recipe: Elixir of the Sages|3500|
13481|Recipe: Elixir of Brute Force|3750|
13482|Recipe: Transmute Air to Fire|0|
13483|Recipe: Transmute Fire to Earth|0|
13484|Recipe: Transmute Earth to Water|3000|
13485|Recipe: Transmute Water to Air|0|
13486|Recipe: Transmute Undeath to Water|3750|
13487|Recipe: Transmute Water to Undeath|3750|
13488|Recipe: Transmute Life to Earth|3750|
13489|Recipe: Transmute Earth to Life|3750|
13490|Recipe: Greater Stoneshield Potion|4000|
13491|Recipe: Elixir of the Mongoose|4000|
13492|Recipe: Purification Potion|5000|
13493|Recipe: Greater Arcane Elixir|5000|
13494|Recipe: Greater Fire Protection Potion|6000|
13495|Recipe: Greater Frost Protection Potion|6000|
13496|Recipe: Greater Nature Protection Potion|6000|
13497|Recipe: Greater Arcane Protection Potion|6000|
13499|Recipe: Greater Shadow Protection Potion|6000|
13500|Recipe: Greater Holy Protection Potion|6000|
13501|Recipe: Major Mana Potion|7500|
13503|Alchemist's Stone|25000|
13506|Flask of Petrification|5000|
13510|Flask of the Titans|5000|
13511|Flask of Distilled Wisdom|5000|
13512|Flask of Supreme Power|5000|
13513|Flask of Chromatic Resistance|5000|
13517|Recipe: Alchemist's Stone|0|
13518|Recipe: Flask of Petrification|10000|
13519|Recipe: Flask of the Titans|10000|
13520|Recipe: Flask of Distilled Wisdom|10000|
13521|Recipe: Flask of Supreme Power|10000|
13522|Recipe: Flask of Chromatic Resistance|10000|
13754|Raw Glossy Mightfish|6|
13755|Raw Winter Squid|7|
13756|Raw Summer Bass|9|
13758|Raw Redgill|4|
13759|Raw Nightfin Snapper|10|
13760|Raw Sunscale Salmon|10|
13851|Hot Wolf Ribs|312|
13856|Runecloth Belt|5112|
13857|Runecloth Tunic|10878|
13858|Runecloth Robe|10917|
13860|Runecloth Cloak|8741|
13863|Runecloth Gloves|6617|
13864|Runecloth Boots|9553|
13865|Runecloth Pants|13555|
13866|Runecloth Headband|11358|
13867|Runecloth Shoulders|12570|
13868|Frostweave Robe|9665|
13869|Frostweave Tunic|9702|
13870|Frostweave Gloves|5471|
13871|Frostweave Pants|13436|
13888|Darkclaw Lobster|12|
13889|Raw Whitescale Salmon|5|
13890|Raw Plated Armorfish|70|
13893|Large Raw Mightfish|15|
13926|Golden Pearl|10000|
13927|Cooked Glossy Mightfish|8|
13928|Grilled Squid|8|
13929|Hot Smoked Bass|10|
13930|Filet of Redgill|5|
13931|Nightfin Soup|12|
13932|Poached Sunscale Salmon|12|
13933|Lobster Stew|14|
13934|Mightfish Steak|18|
13935|Baked Salmon|10|
13939|Recipe: Spotted Yellowtail|4000|16000
13940|Recipe: Cooked Glossy Mightfish|4000|16000
13941|Recipe: Filet of Redgill|4000|16000
13942|Recipe: Grilled Squid|4000|16000
13943|Recipe: Hot Smoked Bass|4000|16000
13945|Recipe: Nightfin Soup|5000|20000
13946|Recipe: Poached Sunscale Salmon|5000|20000
13947|Recipe: Lobster Stew|5000|20000
13948|Recipe: Mightfish Steak|5000|20000
13949|Recipe: Baked Salmon|5000|20000
14042|Cindercloth Vest|10561|
14043|Cindercloth Gloves|5955|
14044|Cindercloth Cloak|9503|
14045|Cindercloth Pants|13480|
14046|Runecloth Bag|5000|
14047|Runecloth|400|
14048|Bolt of Runecloth|2000|
14100|Brightcloth Robe|12089|
14101|Brightcloth Gloves|6066|
14103|Brightcloth Cloak|9716|
14104|Brightcloth Pants|15484|
14106|Felcloth Robe|18053|
14107|Felcloth Pants|13140|
14108|Felcloth Boots|11112|
14111|Felcloth Hood|10775|
14112|Felcloth Shoulders|13509|
14128|Wizardweave Robe|16093|
14130|Wizardweave Turban|12768|
14132|Wizardweave Leggings|12441|
14134|Cloak of Fire|11280|
14136|Robe of Winter Night|17025|
14137|Mooncloth Leggings|18113|
14138|Mooncloth Vest|20042|
14139|Mooncloth Shoulders|15840|
14140|Mooncloth Circlet|16693|
14141|Ghostweave Vest|12859|
14142|Ghostweave Gloves|6087|
14143|Ghostweave Belt|5763|
14144|Ghostweave Pants|14374|
14146|Gloves of Spell Mastery|14084|
14152|Robe of the Archmage|28815|
14153|Robe of the Void|28920|
14154|Truefaith Vestments|29028|
14155|Mooncloth Bag|20000|
14156|Bottomless Bag|40000|
14227|Ironweb Spider Silk|2500|
14256|Felcloth|2000|
14341|Rune Thread|1250|5000
14342|Mooncloth|4000|
14343|Small Brilliant Shard|1|
14344|Large Brilliant Shard|1|
14466|Pattern: Frostweave Tunic|3000|
14467|Pattern: Frostweave Robe|3000|
14468|Pattern: Runecloth Bag|3000|
14469|Pattern: Runecloth Robe|3000|
14470|Pattern: Runecloth Tunic|3000|
14471|Pattern: Cindercloth Vest|3000|
14472|Pattern: Runecloth Cloak|3000|
14473|Pattern: Ghostweave Belt|3000|
14474|Pattern: Frostweave Gloves|3000|
14476|Pattern: Cindercloth Gloves|3500|
14477|Pattern: Ghostweave Gloves|3500|
14478|Pattern: Brightcloth Robe|3500|
14479|Pattern: Brightcloth Gloves|3500|
14480|Pattern: Ghostweave Vest|4000|
14481|Pattern: Runecloth Gloves|4000|
14482|Pattern: Cindercloth Cloak|4000|
14483|Pattern: Felcloth Pants|4000|
14484|Pattern: Brightcloth Cloak|4000|
14485|Pattern: Wizardweave Leggings|4000|
14486|Pattern: Cloak of Fire|10000|
14488|Pattern: Runecloth Boots|5000|
14489|Pattern: Frostweave Pants|5000|
14490|Pattern: Cindercloth Pants|5000|
14491|Pattern: Runecloth Pants|5000|
14492|Pattern: Felcloth Boots|5000|
14493|Pattern: Robe of Winter Night|5000|
14494|Pattern: Brightcloth Pants|5500|
14495|Pattern: Ghostweave Pants|5500|
14496|Pattern: Felcloth Hood|5500|
14497|Pattern: Mooncloth Leggings|5500|
14498|Pattern: Runecloth Headband|6250|
14499|Pattern: Mooncloth Bag|7500|
14500|Pattern: Wizardweave Robe|7500|
14501|Pattern: Mooncloth Vest|7500|
14504|Pattern: Runecloth Shoulders|10000|
14505|Pattern: Wizardweave Turban|10000|
14506|Pattern: Felcloth Robe|10000|
14507|Pattern: Mooncloth Shoulders|10000|
14508|Pattern: Felcloth Shoulders|15000|
14509|Pattern: Mooncloth Circlet|15000|
14510|Pattern: Bottomless Bag|15000|
14511|Pattern: Gloves of Spell Mastery|15000|
14512|Pattern: Truefaith Vestments|15000|
14513|Pattern: Robe of the Archmage|15000|
14514|Pattern: Robe of the Void|15000|
14526|Pattern: Mooncloth|5000|
14529|Runecloth Bandage|500|
14530|Heavy Runecloth Bandage|1000|
14627|Pattern: Bright Yellow Shirt|200|
14630|Pattern: Enchanter's Cowl|250|
14634|Recipe: Frost Oil|625|
14635|Pattern: Gem-studded Leather Belt|750|
14639|Schematic: Minor Recombobulator|375|
15045|Green Dragonscale Breastplate|19938|
15046|Green Dragonscale Leggings|22482|
15047|Red Dragonscale Breastplate|29836|
15048|Blue Dragonscale Breastplate|24409|
15049|Blue Dragonscale Shoulders|20543|
15050|Black Dragonscale Breastplate|26071|
15051|Black Dragonscale Shoulders|21736|
15052|Black Dragonscale Leggings|31933|
15053|Volcanic Breastplate|9501|
15054|Volcanic Leggings|8007|
15055|Volcanic Shoulders|16019|
15056|Stormshroud Armor|20966|
15057|Stormshroud Pants|18728|
15058|Stormshroud Shoulders|17631|
15059|Living Breastplate|24776|
15060|Living Leggings|21277|
15061|Living Shoulders|13803|
15062|Devilsaur Leggings|25709|
15063|Devilsaur Gauntlets|11701|
15064|Warbear Harness|19717|
15065|Warbear Woolies|22233|
15066|Ironfeather Breastplate|23650|
15067|Ironfeather Shoulders|12758|
15068|Frostsaber Tunic|21835|
15069|Frostsaber Leggings|17012|
15070|Frostsaber Gloves|9504|
15071|Frostsaber Boots|11443|
15072|Chimeric Leggings|16233|
15073|Chimeric Boots|11530|
15074|Chimeric Gloves|6867|
15075|Chimeric Vest|18449|
15076|Heavy Scorpid Vest|16604|
15077|Heavy Scorpid Bracers|7615|
15078|Heavy Scorpid Gauntlet|9649|
15079|Heavy Scorpid Leggings|21760|
15080|Heavy Scorpid Helm|18230|
15081|Heavy Scorpid Shoulders|20261|
15082|Heavy Scorpid Belt|10375|
15083|Wicked Leather Gauntlets|6872|
15084|Wicked Leather Bracers|7311|
15085|Wicked Leather Armor|22732|
15086|Wicked Leather Headband|13154|
15087|Wicked Leather Pants|17892|
15088|Wicked Leather Belt|9901|
15090|Runic Leather Armor|22002|
15091|Runic Leather Gauntlets|7195|
15092|Runic Leather Bracers|7656|
15093|Runic Leather Belt|8368|
15094|Runic Leather Headband|14155|
15095|Runic Leather Pants|20885|
15096|Runic Leather Shoulders|17332|
15138|Onyxia Scale Cloak|15198|
15141|Onyxia Scale Breastplate|41937|
15407|Cured Rugged Hide|500|
15408|Heavy Scorpid Scale|500|
15409|Refined Deeprock Salt|1000|
15410|Scale of Onyxia|5000|
15412|Green Dragonscale|500|
15414|Red Dragonscale|1500|
15415|Blue Dragonscale|500|
15416|Black Dragonscale|1000|
15417|Devilsaur Leather|500|
15419|Warbear Leather|600|
15420|Ironfeather|100|
15422|Frostsaber Leather|500|
15423|Chimera Leather|500|
15564|Rugged Armor Kit|1000|
15724|Pattern: Heavy Scorpid Bracers|3000|
15725|Pattern: Wicked Leather Gauntlets|3000|12000
15726|Pattern: Green Dragonscale Breastplate|3000|
15727|Pattern: Heavy Scorpid Vest|3000|
15728|Pattern: Wicked Leather Bracers|3000|
15729|Pattern: Chimeric Gloves|3000|
15730|Pattern: Red Dragonscale Breastplate|3000|
15731|Pattern: Runic Leather Gauntlets|3500|
15732|Pattern: Volcanic Leggings|3500|
15733|Pattern: Green Dragonscale Leggings|3500|
15734|Pattern: Living Shoulders|3500|
15735|Pattern: Ironfeather Shoulders|3500|
15737|Pattern: Chimeric Boots|4000|
15738|Pattern: Heavy Scorpid Gauntlets|4000|
15739|Pattern: Runic Leather Bracers|4000|
15740|Pattern: Frostsaber Boots|4000|
15741|Pattern: Stormshroud Pants|4000|
15742|Pattern: Warbear Harness|4000|
15743|Pattern: Heavy Scorpid Belt|5000|
15744|Pattern: Wicked Leather Headband|5000|
15745|Pattern: Runic Leather Belt|5000|
15746|Pattern: Chimeric Leggings|5000|
15747|Pattern: Frostsaber Leggings|5000|
15748|Pattern: Heavy Scorpid Leggings|5000|
15749|Pattern: Volcanic Breastplate|5000|
15751|Pattern: Blue Dragonscale Breastplate|5000|
15752|Pattern: Living Leggings|5000|
15753|Pattern: Stormshroud Armor|5000|
15755|Pattern: Chimeric Vest|5500|
15756|Pattern: Runic Leather Headband|5500|
15757|Pattern: Wicked Leather Pants|5500|
15758|Pattern: Devilsaur Gauntlets|5500|
15759|Pattern: Black Dragonscale Breastplate|5500|
15760|Pattern: Ironfeather Breastplate|5500|
15761|Pattern: Frostsaber Gloves|6250|
15762|Pattern: Heavy Scorpid Helm|6250|
15763|Pattern: Blue Dragonscale Shoulders|6250|
15764|Pattern: Stormshroud Shoulders|6250|
15765|Pattern: Runic Leather Pants|7500|
15768|Pattern: Wicked Leather Belt|7500|
15770|Pattern: Black Dragonscale Shoulders|7500|
15771|Pattern: Living Breastplate|7500|
15772|Pattern: Devilsaur Leggings|7500|
15773|Pattern: Wicked Leather Armor|10000|
15774|Pattern: Heavy Scorpid Shoulders|10000|
15775|Pattern: Volcanic Shoulders|10000|
15776|Pattern: Runic Leather Armor|10000|
15777|Pattern: Runic Leather Shoulders|15000|
15779|Pattern: Frostsaber Tunic|15000|
15781|Pattern: Black Dragonscale Leggings|15000|
15802|Mooncloth Boots|11648|
15846|Salt Shaker|7500|
15869|Silver Skeleton Key|50|
15870|Golden Skeleton Key|300|
15871|Truesilver Skeleton Key|625|
15872|Arcanite Skeleton Key|625|
15992|Dense Blasting Powder|250|
15993|Thorium Grenade|1500|
15994|Thorium Widget|2500|
15995|Thorium Rifle|19739|
15996|Lifelike Mechanical Toad|2500|
15997|Thorium Shells|10|
15999|Spellpower Goggles Xtreme Plus|9002|
16000|Thorium Tube|3750|
16004|Dark Iron Rifle|29152|
16005|Dark Iron Bomb|1250|
16006|Delicate Arcanite Converter|10000|
16007|Flawless Arcanite Rifle|40625|
16008|Master Engineer's Goggles|11739|
16009|Voice Amplification Modulator|5930|
16022|Arcanite Dragonling|40000|
16023|Masterwork Target Dummy|10000|
16040|Arcane Bomb|4000|
16041|Schematic: Thorium Grenade|3000|12000
16042|Schematic: Thorium Widget|3000|12000
16043|Schematic: Thorium Rifle|3000|
16044|Schematic: Lifelike Mechanical Toad|4000|
16045|Schematic: Spellpower Goggles Xtreme Plus|4000|
16046|Schematic: Masterwork Target Dummy|4000|
16047|Schematic: Thorium Tube|4000|
16048|Schematic: Dark Iron Rifle|4000|
16049|Schematic: Dark Iron Bomb|5000|
16050|Schematic: Delicate Arcanite Converter|5000|
16051|Schematic: Thorium Shells|5000|
16052|Schematic: Voice Amplification Modulator|5000|
16053|Schematic: Master Engineer's Goggles|5000|
16054|Schematic: Arcanite Dragonling|6000|
16055|Schematic: Arcane Bomb|6000|
16056|Schematic: Flawless Arcanite Rifle|6000|
16110|Recipe: Monster Omelet|3000|
16111|Recipe: Spiced Chili Crab|3000|
16112|Manual: Heavy Silk Bandage|550|2200
16113|Manual: Mageweave Bandage|1250|5000
16202|Lesser Eternal Essence|1|
16203|Greater Eternal Essence|1|
16204|Illusion Dust|1|
16206|Arcanite Rod|1000|
16207|Runed Arcanite Rod|1250|
16214|Formula: Enchant Bracer - Greater Intellect|3000|
16215|Formula: Enchant Boots - Greater Stamina|3000|
16216|Formula: Enchant Cloak - Greater Resistance|3000|
16217|Formula: Enchant Shield - Greater Stamina|3000|
16218|Formula: Enchant Bracer - Superior Spirit|3500|
16219|Formula: Enchant Gloves - Greater Agility|3500|
16220|Formula: Enchant Boots - Spirit|4000|
16221|Formula: Enchant Chest - Major Stamina|4000|
16222|Formula: Enchant Shield - Superior Spirit|5000|
16223|Formula: Enchant Weapon - Icy Chill|5000|
16224|Formula: Enchant Cloak - Superior Defense|5000|
16242|Formula: Enchant Chest - Major Intellect|5500|
16243|Formula: Runed Arcanite Rod|5500|
16244|Formula: Enchant Gloves - Greater Strength|6000|
16245|Formula: Enchant Boots - Greater Agility|6000|
16246|Formula: Enchant Bracer - Superior Strength|6000|
16247|Formula: Enchant 2H Weapon - Superior Impact|6000|
16248|Formula: Enchant Weapon - Unholy Weapon|6000|
16249|Formula: Enchant 2H Weapon - Major Intellect|7500|
16250|Formula: Enchant Weapon - Superior Striking|7500|
16251|Formula: Enchant Bracer - Superior Stamina|7500|
16252|Formula: Enchant Weapon - Crusader|7500|
16253|Formula: Enchant Chest - Greater Stats|7500|
16254|Formula: Enchant Weapon - Lifestealing|7500|
16255|Formula: Enchant 2H Weapon - Major Spirit|7500|
16583|Demonic Figurine|2500|10000
16766|Undermine Clam Chowder|100|
16767|Recipe: Undermine Clam Chowder|750|
16979|Flarecore Gloves|14902|
16980|Flarecore Mantle|21365|
16982|Corehound Boots|24397|
16983|Molten Helm|25709|
16984|Black Dragonscale Boots|32653|
16988|Fiery Chain Shoulders|31460|
16989|Fiery Chain Girdle|18610|
17010|Fiery Core|2000|
17011|Lava Core|2000|
17012|Core Leather|1000|
17013|Dark Iron Leggings|26441|
17014|Dark Iron Bracers|12637|
17015|Dark Iron Reaver|63738|
17016|Dark Iron Destroyer|63973|
17017|Pattern: Flarecore Mantle|45000|
17018|Pattern: Flarecore Gloves|20000|
17022|Pattern: Corehound Boots|37500|
17023|Pattern: Molten Helm|40000|
17025|Pattern: Black Dragonscale Boots|40000|
17034|Maple Seed|50|200
17035|Stranglethorn Seed|100|400
17049|Plans: Fiery Chain Girdle|22500|
17051|Plans: Dark Iron Bracers|17500|
17052|Plans: Dark Iron Leggings|45000|
17053|Plans: Fiery Chain Shoulders|50000|
17056|Light Feather|7|
17059|Plans: Dark Iron Reaver|55000|
17060|Plans: Dark Iron Destroyer|55000|
17062|Recipe: Mithril Head Trout|550|2200
17193|Sulfuron Hammer|122311|
17194|Holiday Spices|0|
17196|Holiday Spirits|12|
17197|Gingerbread Cookie|10|
17198|Egg Nog|9|
17200|Recipe: Gingerbread Cookie|6|
17201|Recipe: Egg Nog|60|
17202|Snowball|0|
17203|Sulfuron Ingot|100000|
17222|Spider Sausage|300|
17704|Edge of Winter|9178|
17706|Plans: Edge of Winter|950|
17708|Elixir of Frost Power|35|
17709|Recipe: Elixir of Frost Power|500|
17716|Snowmaster 9000|7500|
17720|Schematic: Snowmaster 9000|600|
17721|Gloves of the Greatfather|2268|
17722|Pattern: Gloves of the Greatfather|700|
17723|Green Holiday Shirt|750|
17724|Pattern: Green Holiday Shirt|375|
17725|Formula: Enchant Weapon - Winter's Might|750|
17771|Elementium Bar|100000|
17967|Refined Scale of Onyxia|5000|
18045|Tender Wolf Steak|300|
18046|Recipe: Tender Wolf Steak|3000|12000
18168|Force Reactive Disk|56416|
18232|Field Repair Bot 74A|10000|
18235|Schematic: Field Repair Bot 74A|25000|
18238|Shadowskin Gloves|3321|
18239|Pattern: Shadowskin Gloves|875|
18240|Ogre Tannin|0|
18251|Core Armor Kit|5000|
18252|Pattern: Core Armor Kit|50000|
18253|Major Rejuvenation Potion|15|
18254|Runn Tum Tuber Surprise|18|
18255|Runn Tum Tuber|15|
18256|Imbued Vial|1500|6000
18257|Recipe: Major Rejuvenation Potion|50000|
18258|Gordok Ogre Suit|0|
18259|Formula: Enchant Weapon - Spell Power|7500|
18260|Formula: Enchant Weapon - Healing Power|7500|
18262|Elemental Sharpening Stone|1250|
18263|Flarecore Wraps|16911|
18264|Plans: Elemental Sharpening Stone|25000|
18265|Pattern: Flarecore Wraps|30000|
18267|Recipe: Runn Tum Tuber Surprise|5000|
18282|Core Marksman Rifle|66347|
18283|Biznicks 247x128 Accurascope|25000|
18290|Schematic: Biznicks 247x128 Accurascope|30000|
18291|Schematic: Force Reactive Disk|30000|
18292|Schematic: Core Marksman Rifle|30000|
18294|Draught of Greater Water Breathing|250|
18405|Belt of the Archmage|14744|
18407|Felcloth Gloves|11139|
18408|Inferno Gloves|11178|
18409|Mooncloth Gloves|11219|
18413|Cloak of Warding|17070|
18414|Pattern: Belt of the Archmage|30000|
18415|Pattern: Felcloth Gloves|10000|
18416|Pattern: Inferno Gloves|10000|
18417|Pattern: Mooncloth Gloves|10000|
18418|Pattern: Cloak of Warding|10000|
18486|Mooncloth Robe|21683|
18487|Pattern: Mooncloth Robe|10000|
18504|Girdle of Insight|14126|
18506|Mongoose Boots|21340|
18508|Swift Flight Bracers|17194|
18509|Chromatic Cloak|23006|
18510|Hide of the Wild|20889|
18511|Shifting Cloak|20971|
18512|Larval Acid|4000|
18514|Pattern: Girdle of Insight|15000|
18515|Pattern: Mongoose Boots|15000|
18516|Pattern: Swift Flight Bracers|15000|
18517|Pattern: Chromatic Cloak|40000|
18518|Pattern: Hide of the Wild|40000|
18519|Pattern: Shifting Cloak|40000|
18562|Elementium Ore|100000|
18567|Elemental Flux|37500|150000
18587|Goblin Jumper Cables XL|2000|
18588|Ez-Thro Dynamite II|200|
18592|Plans: Sulfuron Hammer|20000|
18594|Powerful Seaforium Charge|3000|
18631|Truesilver Transformer|3000|
18634|Gyrofreeze Ice Reflector|12500|
18637|Major Recombobulator|600|
18638|Hyper-Radiant Flame Reflector|12500|
18639|Ultra-Flash Shadow Reflector|12500|
18641|Dense Dynamite|500|
18645|Gnomish Alarm-O-Bot|1500|
18647|Schematic: Red Firework|450|
18648|Schematic: Green Firework|450|
18649|Schematic: Blue Firework|450|1800
18650|Schematic: EZ-Thro Dynamite II|1250|
18651|Schematic: Truesilver Transformer|3000|12000
18652|Schematic: Gyrofreeze Ice Reflector|3000|
18653|Schematic: Goblin Jumper Cables XL|4000|
18654|Schematic: Gnomish Alarm-O-Bot|4000|
18655|Schematic: Major Recombobulator|4000|
18656|Schematic: Powerful Seaforium Charge|4000|
18657|Schematic: Hyper-Radiant Flame Reflector|5000|
18658|Schematic: Ultra-Flash Shadow Reflector|6000|
18660|World Enlarger|7500|
18661|Schematic: World Enlarger|3000|
18662|Heavy Leather Ball|5|
18731|Pattern: Heavy Leather Ball|500|2000
18948|Barbaric Bracers|1589|
18949|Pattern: Barbaric Bracers|500|
18984|Dimensional Ripper - Everlook|5000|
18986|Ultrasafe Transporter: Gadgetzan|5000|
19026|Snake Burst Firework|250|
19027|Schematic: Snake Burst Firework|1250|
19043|Heavy Timbermaw Belt|13291|
19044|Might of the Timbermaw|11116|
19047|Wisdom of the Timbermaw|9232|
19048|Heavy Timbermaw Boots|28061|
19049|Timbermaw Brawlers|15576|
19050|Mantle of the Timbermaw|18758|
19051|Girdle of the Dawn|9365|
19052|Dawn Treaders|17621|
19056|Argent Boots|12941|
19057|Gloves of the Dawn|11606|
19058|Golden Mantle of the Dawn|21845|
19059|Argent Shoulders|17541|
19148|Dark Iron Helm|25399|
19149|Lava Belt|21248|
19156|Flarecore Robe|34911|
19157|Chromatic Gauntlets|31943|
19162|Corehound Belt|27831|
19163|Molten Belt|27931|
19164|Dark Iron Gauntlets|22425|
19165|Flarecore Leggings|45006|
19166|Black Amnesty|92896|
19167|Blackfury|116531|
19168|Blackguard|102890|
19169|Nightfall|129112|
19170|Ebon Hand|103689|
19202|Pattern: Heavy Timbermaw Belt|5500|
19203|Plans: Girdle of the Dawn|5500|
19204|Pattern: Heavy Timbermaw Boots|10000|
19205|Plans: Gloves of the Dawn|10000|
19206|Plans: Dark Iron Helm|15000|
19207|Plans: Dark Iron Gauntlets|20000|
19208|Plans: Black Amnesty|17500|
19209|Plans: Blackfury|17500|
19210|Plans: Ebon Hand|30000|
19211|Plans: Blackguard|30000|
19212|Plans: Nightfall|30000|
19215|Pattern: Wisdom of the Timbermaw|5500|
19216|Pattern: Argent Boots|5500|
19217|Pattern: Argent Shoulders|10000|
19218|Pattern: Mantle of the Timbermaw|10000|
19219|Pattern: Flarecore Robe|15000|
19220|Pattern: Flarecore Leggings|22500|
19326|Pattern: Might of the Timbermaw|5500|
19327|Pattern: Timbermaw Brawlers|10000|
19328|Pattern: Dawn Treaders|5500|
19329|Pattern: Golden Mantle of the Dawn|10000|
19330|Pattern: Lava Belt|15000|
19331|Pattern: Chromatic Gauntlets|22500|
19332|Pattern: Corehound Belt|22500|
19333|Pattern: Molten Belt|22500|
19440|Powerful Anti-Venom|500|
19441|Huge Venom Sac|1500|
19442|Formula: Powerful Anti-Venom|25000|
19444|Formula: Enchant Weapon - Strength|7500|
19445|Formula: Enchant Weapon - Agility|7500|
19446|Formula: Enchant Bracer - Mana Regeneration|7500|
19447|Formula: Enchant Bracer - Healing|15000|
19448|Formula: Enchant Weapon - Mighty Spirit|20000|
19449|Formula: Enchant Weapon - Mighty Intellect|25000|
19682|Bloodvine Vest|25035|
19683|Bloodvine Leggings|25129|
19684|Bloodvine Boots|18915|
19685|Primal Batskin Jerkin|31644|
19686|Primal Batskin Gloves|15880|
19687|Primal Batskin Bracers|15939|
19688|Blood Tiger Breastplate|31993|
19689|Blood Tiger Shoulders|24082|
19690|Bloodsoul Breastplate|39683|
19691|Bloodsoul Shoulders|30000|
19692|Bloodsoul Gauntlets|19980|
19693|Darksoul Breastplate|24192|
19694|Darksoul Leggings|24286|
19695|Darksoul Shoulders|18285|
19726|Bloodvine|500|
19764|Pattern: Bloodvine Vest|12500|
19765|Pattern: Bloodvine Leggings|12500|
19766|Pattern: Bloodvine Boots|12500|
19767|Primal Bat Leather|2000|
19768|Primal Tiger Leather|2000|
19769|Pattern: Primal Batskin Jerkin|12500|
19770|Pattern: Primal Batskin Gloves|12500|
19771|Pattern: Primal Batskin Bracers|12500|
19772|Pattern: Blood Tiger Breastplate|12500|
19773|Pattern: Blood Tiger Shoulders|12500|
19774|Souldarite|5000|
19776|Plans: Bloodsoul Breastplate|12500|
19777|Plans: Bloodsoul Shoulders|12500|
19778|Plans: Bloodsoul Gauntlets|12500|
19779|Plans: Darksoul Breastplate|12500|
19780|Plans: Darksoul Leggings|12500|
19781|Plans: Darksoul Shoulders|12500|
19931|Gurubashi Mojo Madness|0|
19943|Massive Mojo|2000|
19998|Bloodvine Lens|23211|
19999|Bloodvine Goggles|18639|
20000|Schematic: Bloodvine Goggles|30000|
20001|Schematic: Bloodvine Lens|12500|
20002|Greater Dreamless Sleep Potion|1000|
20004|Major Troll's Blood Elixir|1000|
20007|Mageblood Elixir|1000|
20008|Living Action Potion|600|
20011|Recipe: Mageblood Elixir|12500|
20012|Recipe: Greater Dreamless Sleep|12500|
20013|Recipe: Living Action Potion|12500|
20014|Recipe: Major Troll's Blood Elixir|12500|
20039|Dark Iron Boots|31709|
20040|Plans: Dark Iron Boots|20000|
20074|Heavy Crocolisk Stew|300|
20075|Recipe: Heavy Crocolisk Stew|500|
20254|Pattern: Warbear Woolies|5000|
20295|Blue Dragonscale Leggings|31083|
20296|Green Dragonscale Gauntlets|12590|
20380|Dreamscale Breastplate|57958|
20381|Dreamscale|5000|
20424|Sandworm Meat|175|
20452|Smoked Desert Dumplings|250|
20476|Sandstalker Bracers|16401|
20477|Sandstalker Gauntlets|16898|
20478|Sandstalker Breastplate|33917|
20479|Spitfire Breastplate|34036|
20480|Spitfire Gauntlets|17078|
20481|Spitfire Bracers|17139|
20498|Silithid Chitin|1000|
20500|Light Silithid Carapace|2000|
20501|Heavy Silithid Carapace|2000|
20520|Dark Rune|2000|
20537|Runed Stygian Boots|17736|
20538|Runed Stygian Leggings|23733|
20539|Runed Stygian Belt|11908|
20546|Pattern: Runed Stygian Leggings|10000|
20547|Pattern: Runed Stygian Boots|10000|
20548|Pattern: Runed Stygian Belt|10000|
20549|Darkrune Gauntlets|11484|
20550|Darkrune Breastplate|23051|
20551|Darkrune Helm|17352|
20553|Plans: Darkrune Gauntlets|15000|
20554|Plans: Darkrune Breastplate|15000|
20555|Plans: Darkrune Helm|15000|
20575|Black Whelp Tunic|743|
20576|Pattern: Black Whelp Tunic|350|
20725|Nexus Crystal|1|
20726|Formula: Enchant Gloves - Threat|25000|
20727|Formula: Enchant Gloves - Shadow Power|25000|
20728|Formula: Enchant Gloves - Frost Power|25000|
20729|Formula: Enchant Gloves - Fire Power|25000|
20730|Formula: Enchant Gloves - Healing Power|25000|
20731|Formula: Enchant Gloves - Superior Agility|25000|
20732|Formula: Enchant Cloak - Greater Fire Resistance|25000|
20733|Formula: Enchant Cloak - Greater Nature Resistance|25000|
20734|Formula: Enchant Cloak - Stealth|25000|
20735|Formula: Enchant Cloak - Subtlety|25000|
20736|Formula: Enchant Cloak - Dodge|25000|
20744|Minor Wizard Oil|100|
20745|Minor Mana Oil|500|
20746|Lesser Wizard Oil|1000|
20747|Lesser Mana Oil|1000|
20748|Brilliant Mana Oil|1000|
20749|Brilliant Wizard Oil|1000|
20750|Wizard Oil|1000|
20752|Formula: Minor Mana Oil|750|3000
20753|Formula: Lesser Wizard Oil|1000|4000
20754|Formula: Lesser Mana Oil|2500|
20755|Formula: Wizard Oil|5000|
20756|Formula: Brilliant Wizard Oil|10000|
20757|Formula: Brilliant Mana Oil|10000|
20758|Formula: Minor Wizard Oil|125|500
20761|Recipe: Transmute Elemental Fire|30000|
21023|Dirge's Kickin' Chimaerok Chops|250|
21024|Chimaerok Tenderloin|0|
21025|Recipe: Dirge's Kickin' Chimaerok Chops|1250|
21071|Raw Sagefish|25|
21072|Smoked Sagefish|40|
21099|Recipe: Smoked Sagefish|125|500
21153|Raw Greater Sagefish|125|
21154|Festival Dress|1|
21217|Sagefish Delight|125|
21219|Recipe: Sagefish Delight|1250|5000
21277|Tranquil Mechanical Yeti|1250|
21278|Stormshroud Gloves|13212|
21340|Soul Pouch|5000|
21341|Felcloth Bag|20000|
21342|Core Felcloth Bag|80000|
21358|Pattern: Soul Pouch|3000|
21371|Pattern: Core Felcloth Bag|20000|
21542|Festival Suit|1|
21546|Elixir of Holy Power|35|
21547|Recipe: Elixir of Holy Power|2500|
21548|Pattern: Stormshroud Gloves|15000|
21557|Small Red Rocket|6|
21558|Small Blue Rocket|6|
21559|Small Green Rocket|6|
21560|Small Purple Rocket|2|
21561|Small White Rocket|6|
21562|Small Yellow Rocket|6|
21569|Firework Launcher|0|
21570|Cluster Launcher|0|
21571|Blue Rocket Cluster|25|
21574|Green Rocket Cluster|25|
21575|Purple Rocket Cluster|25|
21576|Red Rocket Cluster|25|
21577|White Rocket Cluster|25|
21578|Yellow Rocket Cluster|25|
21589|Large Blue Rocket|12|
21590|Large Green Rocket|12|
21591|Large Purple Rocket|12|
21592|Large Red Rocket|12|
21593|Large White Rocket|12|
21595|Large Yellow Rocket|12|
21714|Large Blue Rocket Cluster|50|
21716|Large Green Rocket Cluster|50|
21717|Large Purple Rocket Cluster|50|
21718|Large Red Rocket Cluster|50|
21719|Large White Rocket Cluster|50|
21720|Large Yellow Rocket Cluster|50|
21722|Pattern: Festival Dress|1250|
21723|Pattern: Festival Suit|1250|
21724|Schematic: Small Blue Rocket|175|
21725|Schematic: Small Green Rocket|175|
21726|Schematic: Small Red Rocket|175|
21727|Schematic: Large Blue Rocket|275|
21728|Schematic: Large Green Rocket|275|
21729|Schematic: Large Red Rocket|275|
21730|Schematic: Blue Rocket Cluster|875|
21731|Schematic: Green Rocket Cluster|875|
21732|Schematic: Red Rocket Cluster|875|
21733|Schematic: Large Blue Rocket Cluster|4000|
21734|Schematic: Large Green Rocket Cluster|4000|
21735|Schematic: Large Red Rocket Cluster|4000|
21737|Schematic: Cluster Launcher|4000|
21738|Schematic: Firework Launcher|875|
22191|Obsidian Mail Tunic|73128|
22194|Black Grasp of the Destroyer|33521|
22195|Light Obsidian Belt|22885|
22196|Thick Obsidian Breastplate|49624|
22197|Heavy Obsidian Belt|14282|
22198|Jagged Obsidian Shield|67440|
22202|Small Obsidian Shard|2500|
22203|Large Obsidian Shard|5000|
22219|Plans: Jagged Obsidian Shield|12500|
22220|Plans: Black Grasp of the Destroyer|12500|
22221|Plans: Obsidian Mail Tunic|20000|
22222|Plans: Thick Obsidian Breastplate|20000|
22246|Enchanted Mageweave Pouch|2500|
22248|Enchanted Runecloth Bag|10000|
22249|Big Bag of Enchantment|30000|
22251|Cenarion Herb Bag|10000|
22252|Satchel of Cenarius|30000|
22307|Pattern: Enchanted Mageweave Pouch|1500|6000
22308|Pattern: Enchanted Runecloth Bag|5000|
22309|Pattern: Big Bag of Enchantment|12500|
22310|Pattern: Cenarion Herb Bag|5000|
22312|Pattern: Satchel of Cenarius|12500|
22383|Sageblade|84291|
22384|Persuader|80554|
22385|Titanic Leggings|25276|
22388|Plans: Titanic Leggings|15000|
22389|Plans: Sageblade|20000|
22390|Plans: Persuader|20000|
22392|Formula: Enchant 2H Weapon - Agility|6250|
22652|Glacial Vest|69171|
22654|Glacial Gloves|34846|
22655|Glacial Wrists|34973|
22658|Glacial Cloak|53045|
22660|Gaea's Embrace|24601|
22661|Polar Tunic|89377|
22662|Polar Gloves|44851|
22663|Polar Bracers|46175|
22664|Icy Scale Breastplate|100642|
22665|Icy Scale Bracers|50516|
22666|Icy Scale Gauntlets|50712|
22669|Icebane Breastplate|68390|
22670|Icebane Gauntlets|34321|
22671|Icebane Bracers|34452|
22682|Frozen Rune|20000|
22683|Pattern: Gaea's Embrace|22500|
22703|Plans: Icebane Breastplate|37500|
22704|Plans: Icebane Gauntlets|37500|
22705|Plans: Icebane Bracers|37500|
22728|Steam Tonk Controller|5000|
22729|Schematic: Steam Tonk Controller|2000|
22756|Sylvan Vest|33164|
22757|Sylvan Crown|24961|
22758|Sylvan Shoulders|25051|
22759|Bramblewood Helm|29190|
22760|Bramblewood Boots|29302|
22761|Bramblewood Belt|19607|
22772|Pattern: Sylvan Shoulders|12500|
22773|Pattern: Sylvan Crown|12500|
22774|Pattern: Sylvan Vest|12500|
23567|DEPRECATED ITEM|0|
23684|Crystal Infused Bandage|1500|
34085|Red Winter Clothes|7|
34087|Green Winter Clothes|7|
34261|Pattern: Green Winter Clothes|1250|
34319|Pattern: Red Winter Clothes|1250|
210147|Shredder Autosalvage Unit|0|
210178|Schematic: Shredder Autosalvage Unit|3000|
210708|Elixir of Coalesced Regret|40|
210709|Recipe: Elixir of Coalesced Regret|25|
210779|Plans: Mantle of the Second War|1000|
210781|Phoenix Bindings|744|
211247|Pattern: Phoenix Bindings|1000|
211427|Soul Vessel|0|
211845|Blackfathom Sharpening Stone|125|
212230|Schematic: Soul Vessel|675|
213369|Faintly Glowing Leather|280|
213370|Irradiated Leather Scraps|0|
213371|Crate of Tainted Gniodine Solution|0|
213373|Reflective Scrapmetal|0|
213376|Low-Background Truesilver Plates|0|
213378|Unstable Microfilament|0|
213379|Hyperconductive Arcano-Filament|280|
213381|Pile of Tarnished Gears|0|
213383|Polished Truesilver Gears|0|
215129|Formula: Enchant Weapon - Dismantle|1280|
215138|Formula: Enchant Chest - Retricutioner|1280|
215141|Enchanted Sigil: Innovation|1280|
215152|Pattern: Glowing Gneuro-Linked Cowl|1280|
215153|Schematic: Whirling Truesilver Gearwall|1280|
215155|Plans: Tempered Interference-Negating Helmet|1280|
215156|Schematic: Hyperconductive Goldwrap|1500|
215163|Recipe: Mildly-Irradiated Rejuvenation Potion|1280|
215365|Invoker's Mantle|1371|
215366|Invoker's Cord|864|
215367|Pattern: Faintly Glowing Leather|1875|
215368|Pattern: Hyperconductive Arcano-Filament|1875|
215369|Pattern: Invoker's Cord|175|
215370|Pattern: Invoker's Mantle|175|
215383|Plans: Reflective Truesilver Braincage|1280|
215384|Plans: Low-Background Truesilver Plates|2000|
215429|Schematic: Polished Truesilver Gears|1280|
215430|Gnomeregan Fallout|250|
215431|Schematic: High-Yield Radiation Bomb|1280|
215432|Schematic: Ez-Thro Radiation Bomb|1280|
215433|Recipe: Insulating Gniodine|2000|
217244|Pattern: Crimson Silk Robe|1250|
217249|Pattern: Earthen Silk Belt|375|
217251|Pattern: Crimson Silk Shoulders|350|
217254|Pattern: Boots of the Enchanter|275|
217258|Pattern: Enchanter's Cowl|250|
217260|Pattern: Big Voodoo Mask|1000|
217262|Pattern: Big Voodoo Robe|1000|
217264|Pattern: Guardian Leather Bracers|700|
217266|Pattern: Guardian Belt|162|
217270|Turtle Scale Gloves|3477|
217271|Pattern: Turtle Scale Gloves|875|
217273|Golden Scale Gauntlets|3689|
217274|Plans: Golden Scale Gauntlets|1250|
217276|Plans: Golden Scale Boots|1250|
217278|Plans: Golden Scale Cuirass|1100|
217280|Plans: Golden Scale Coif|1100|
217282|Plans: Moonsteel Broadsword|1100|
217284|Plans: Golden Scale Shoulders|850|
217286|Plans: Golden Scale Leggings|800|
217287|Greater Mystic Wand|600|
217308|Enchanted Sigil: Innovation|0|
217398|Lesser Arcane Elixir|400|
217399|Recipe: Lesser Arcane Elixir|5000|
220606|Idol of the Dream|11850|
220792|Scroll of Spatial Mending|150|
221336|Schematic: Goblin Mining Helmet|0|
223163|Formula: Scroll of Spatial Mending|1280|
227727|Plans: Sulfuron Hammer|20000|
227844|Leather-Reinforced Runecloth Bag|40000|
227898|Pattern: Honed Blue Dragonscale Breastplate|5000|
227899|Pattern: Honed Blue Dragonscale Shoulders|6250|
227900|Pattern: Living Green Dragonscale Leggings|3500|
227901|Plans: Tempered Dark Iron Plate|3000|
227902|Pattern: Hardened Black Dragonscale Breastplate|5500|
227903|Pattern: Hardened Black Dragonscale Leggings|15000|
227904|Pattern: Hardened Black Dragonscale Shoulders|7500|
227905|Plans: Skyrider's Masterwork Stormhammer|20000|
227906|Pattern: Masterwork Volcanic Breastplate|5000|
227907|Pattern: Masterwork Volcanic Shoulders|10000|
227908|Pattern: Masterwork Volcanic Leggings|3500|
227909|Plans: Fiery Plate Gauntlets of the Hidden Technique|5000|
227910|Pattern: Brilliant Chromatic Cloak|40000|
228114|Plans: Refined Arcanite Reaper|20000|
228117|Plans: Refined Arcanite Champion|20000|
228119|Pattern: Devilcore Gauntlets|5500|
228120|Pattern: Devilcore Leggings|7500|
228121|Pattern: Leather-Reinforced Runecloth Bag|0|
228175|Libram of Holy Alacrity|0|
228176|Totem of Thunder|0|
228250|Plans: Stronger-hold Gauntlets|20000|
228251|Pattern: Living Green Dragonscale Gauntlets|3500|
228276|Pattern: Mastercrafted Shifting Cloak|40000|
228301|Pattern: Swift Flight Vambraces|15000|
228303|Pattern: Incandescent Mooncloth Robe|10000|
228309|Pattern: Living Green Dragonscale Breastplate|3000|
228310|Plans: Hardened Frostguard|20000|
228311|Plans: Finely-Enchanted Battlehammer|5000|
228312|Plans: Invincible Mail|20000|
228313|Plans: Tempest Gauntlets|10000|
228314|Plans: Warcrest of the Great Chief|15000|
228315|Plans: Sageblade of the Archmagus|20000|
228316|Pattern: Incandescent Mooncloth Vest|7500|
228317|Pattern: Incandescent Mooncloth Circlet|15000|
228318|Pattern: Incandescent Mooncloth Leggings|5500|
228319|Pattern: Girdle of Arcane Insight|15000|
228477|Pattern: Embroidered Belt of the Archmage|30000|
228978|Enchanted Sigil: Flowing Waters|0|
228979|Enchanted Sigil: Flowing Waters|25000|
228980|Conductive Shield Coating|400|
228981|Formula: Conductive Shield Coating|5000|
228982|Formula: Enchant Shield - Law of Nature|25000|
228993|Pattern: Bottomless Bag|15000|
232433|Dense Runecloth Bandage|2000|
232434|Manual: Dense Runecloth Bandage|22000|
232438|Smoked Redgill|5|
232443|Recipe: Smoked Redgill|4000|
232610|Formula: Magnificent Trollshine|10000|
232611|Magnificent Trollshine|1000|
234012|Hive Thistle|15|
236754|Recipe: Distilled Firewater|2500|
236872|Schematic: Creepy Censor Sensors|0|
237023|Pop-Up Shrub|0|
238298|Pattern: Scarlet Augur's Hood|0|
238299|Pattern: Scarlet Augur's Mantle|0|
238300|Pattern: Scarlet Augur's Vestments|0|
238301|Pattern: Scarlet Augur's Cuffs|0|
238302|Pattern: Scarlet Augur's Mitts|0|
238303|Pattern: Scarlet Augur's Strap|0|
238304|Pattern: Scarlet Augur's Leggings|0|
238305|Pattern: Scarlet Augur's Soles|0|
238306|Pattern: Scarlet Infiltrator's Bandana|0|
238307|Pattern: Scarlet Infiltrator's Shoulderpads|0|
238308|Pattern: Scarlet Infiltrator's Vest|0|
238309|Pattern: Scarlet Infiltrator's Bracers|0|
238310|Pattern: Scarlet Infiltrator's Gloves|0|
238311|Pattern: Scarlet Infiltrator's Belt|0|
238312|Pattern: Scarlet Infiltrator's Trousers|0|
238313|Pattern: Scarlet Infiltrator's Shoes|0|
238314|Pattern: Scarlet Huntsman's Coif|0|
238315|Pattern: Scarlet Huntsman's Pauldrons|0|
238316|Pattern: Scarlet Huntsman's Chain|0|
238317|Pattern: Scarlet Huntsman's Wristguards|0|
238318|Pattern: Scarlet Huntsman's Handguards|0|
238319|Pattern: Scarlet Huntsman's Clasp|0|
238320|Pattern: Scarlet Huntsman's Legguards|0|
238321|Pattern: Scarlet Huntsman's Boots|0|
238322|Plans: Scarlet Soldier's Helmet|0|
238323|Plans: Scarlet Soldier's Spaulders|0|
238324|Plans: Scarlet Soldier's Chestplate|0|
238325|Plans: Scarlet Soldier's Protectors|0|
238326|Plans: Scarlet Soldier's Grips|0|
238327|Plans: Scarlet Soldier's Waistguard|0|
238328|Plans: Scarlet Soldier's Legplates|0|
238329|Plans: Scarlet Soldier's Stompers|0|
238637|Prowler Steak|250|
238638|Filet o' Flank|250|
238639|Sunrise Omelette|250|
238641|Specklefin Feast|250|
238642|Grand Lobster Banquet|250|
238645|Recipe: Prowler Steak|1875|
238646|Recipe: Filet o' Flank|1875|
238647|Recipe: Sunrise Omelette|1875|
238649|Recipe: Specklefin Feast|1875|
238650|Recipe: Grand Lobster Banquet|1875|
238789|Schematic: Semisafe Transporter: New Avalon|1875|
238927|Pattern: Scarlet Quiver|1875|
238928|Pattern: Scarlet Ammo Pouch|1875|
239016|Holy Salts|0|
239017|Exquisite Spices|0|
239147|Crusader's Knapsack|0|
239148|Crimson Dawnwoven Bag|0|
239149|Pattern: Crusader's Knapsack|1875|
239150|Pattern: Crimson Dawnwoven Bag|1875|
239222|Schematic: Pop-Up Shrub|1875|
241191|Formula: Enchant Weapon - Grand Crusader|7500|
241195|Formula: Enchant 2H Weapon - Grand Arcanist|7500|
241201|Formula: Enchant Weapon - Grand Sorcerer|7500|
241650|Major Discolored Healing Potion|25|
241651|Recipe: Major Discolored Healing Potion|250|
242361|Formula: Enchant 2H Weapon - Grand Inquisitor|7500|
246948|Distilled Firewater|200|
247239|Lesser Discolored Healing Potion|25|
247240|Discolored Healing Potion|75|
247241|Greater Discolored Healing Potion|125|
247242|Superior Discolored Healing Potion|250|
247754|Minor Arcane Elixir|5|
247755|Elixir of Minor Force|25|
247786|Mote of Magic|1|10
247789|Novice's Practice Wand|5|
248815|Heavy Thorium Ore|375|
248819|Fel Crystal|3000|
248820|Torbernite|15000|
248821|Demonsage|225|
248822|Death Lotus|1500|
248823|Marefoil|150|
248824|Fel Hide|750|
248825|Fel Leather|750|
249144|Twisted Nether Wand|1000|
249232|Lesser Eternal Wand|2000|
249234|Dreambough Wand|1500|
249237|Greater Eternal Wand|2500|
249274|Stranglevine|250|
249385|Brilliant Wand|5263|
249391|Pyrite|100|
249392|Glimmering Staff|601|
249393|Soulstaff|601|
249394|Orb of Mystic Insight|499|
249395|Orb of Souls|496|
249396|Mystic Mushroom|499|
249397|Tenets of the Silver Hand|450|
249398|Polished Driftwood Icon|499|
249399|Frilled Lichen|30|
249409|Cerulean Dye|75|
249410|Sulfuric Acid|125|
249424|Rosecap|95|
249425|Bauxite|250|
249426|Pitchblende|375|
249427|Pristine Leather|125|
249428|Pristine Hide|250|
249429|Pristine Scale|375|
249430|Magenta Dye|250|
249431|Viridian Dye|375|
249432|Sandpaper|250|
249441|Talons of Wrath|2001|
249442|Libram of Invocation|2655|
249443|Totem of Ancestral Protection|4752|
249453|Radiant Staff|601|
249454|Dreamstaff|601|
249455|Truesilver Conduit|2156|
249456|Twisting Essence Jar|2156|
249469|Frozen Heart of the Mountain|1500|
249470|Molten Heart of the Mountain|1500|
249473|Dormant Heart of the Mountain|1500|
249474|Formula: Enchant Bracer - Minor Intellect|2000|
249475|Formula: Enchant Bracer - Minor Healing Power|2000|
249476|Formula: Mystic Mushroom|650|
249477|Formula: Tenets of the Silver Hand|650|
249478|Formula: Polished Driftwood Icon|650|
249479|Formula: Enchant Weapon - Insight|700|
249480|Formula: Enchant Weapon - Recovery|700|
249481|Formula: Enchant Weapon - Revelation|700|
249482|Formula: Glimmering Staff|700|
249483|Formula: Soulstaff|700|
249484|Formula: Orb of Mystic Insight|700|
249485|Formula: Orb of Souls|700|
249486|Formula: Enchant Bracer - Lesser Agility|2000|
249487|Formula: Twisted Nether Wand|2000|
249488|Formula: Enchant Bracer - Agility|2000|
249489|Formula: Enchant Bracer - Lesser Healing Power|2000|
249493|Formula: Talons of Wrath|1050|
249494|Formula: Libram of Invocation|1050|
249495|Formula: Totem of Ancestral Protection|1050|
249496|Formula: Enchant Necklace - Strength|1050|
249502|Formula: Enchant Necklace - Spell Power|1050|
249503|Formula: Enchant Necklace - Healing Power|1050|
249504|Formula: Enchant Necklace - Agility|1050|
249505|Formula: Enchant Necklace - Deflection|1050|
249506|Formula: Radiant Staff|1100|
249507|Formula: Dreamstaff|1100|
249508|Formula: Truesilver Conduit|1100|
249509|Formula: Twisting Essence Jar|1100|
249510|Formula: Enchant Chest - Absorption|1100|
249511|Formula: Enchant 2H Weapon - Lesser Agility|2000|
249512|Formula: Dreambough Wand|2000|
249513|Formula: Enchant 2H Weapon - Lesser Strength|2000|
249514|Formula: Enchant Bracer - Greater Agility|2000|
249515|Formula: Lesser Eternal Wand|2000|
249516|Formula: Enchant Gloves - Advanced Skinning|2000|
249519|Formula: Frozen Heart of the Mountain|2000|
249520|Formula: Molten Heart of the Mountain|2000|
249521|Formula: Dormant Heart of the Mountain|2000|
249522|Formula: Greater Eternal Wand|2000|
249523|Formula: Enchant 2H Weapon - Strength|2000|
249524|Formula: Enchant Bracer - Superior Agility|2000|
249525|Formula: Enchant 2H Weapon - Mighty Spell Power|1500|
249526|Formula: Enchant 2H Weapon - Mighty Healing Power|1500|
249529|Formula: Idol of the Dream|1500|
249530|Formula: Libram of Holy Alacrity|1500|
249532|Formula: Totem of Thunder|1500|
249534|Formula: Enchant Gloves - Arcane Power|1500|
249535|Formula: Enchant Gloves - Natural Power|1500|
249536|Formula: Enchant Gloves - Holy Power|1500|
249537|Formula: Brilliant Wand|1375|
249538|Formula: Enchant Bracer - Superior Intellect|1500|
249539|Formula: Enchant Bracer - Superior Deflection|1500|
249726|Azerothium Bar|3000|
249796|Hyjal Berries|150|
249865|Peace Tea|1|
249866|Royal Tea|1|
249867|Root Tea|1|
249868|Triage Tea|1|
249869|Sunny Tea|1|
249870|Sage's Tea|1|
249871|Venomous Smoothie|1|
249872|Slimy Smoothie|1|
249873|Mrrggl Smrrthle|1|
249874|Calcified Smoothie|1|
249875|Spicy Smoothie|1|
249876|Wicked Smoothie|1|
249879|Recipe: Peace Tea|10|
249880|Recipe: Royal Tea|1875|
249881|Recipe: Root Tea|1875|
249882|Recipe: Triage Tea|1875|
249883|Recipe: Sunny Tea|1875|
249884|Recipe: Sage's Tea|1875|
249885|Recipe: Venomous Smoothie|125|
249886|Recipe: Slimy Smoothie|500|
249887|Recipe: Mrrggl Smrrthle|625|
249888|Recipe: Calcified Smoothie|900|
249889|Recipe: Spicy Smoothie|1000|
249890|Recipe: Wicked Smoothie|1250|
250065|Savory Stag Sliders|150|
250066|Soaring Pamplona|5|
250067|Bat Hachee|10|
250068|Savory Turtle Stew|6|
250069|Flank au Poivre|25|
250070|Bear Bruscitti|25|
250071|Steaming Stag Steak|10|
250072|Swiftstrike Steak|40|
250073|Raging Raptor Ribs|125|
250074|Bear Brisket|125|
250075|Prehistoric Pulled Raptor|10|
250076|Raptor Rouladen|10|
250077|Twice-Spiced Raptor Slice|9|
250078|Giant Scrambled Eggs|18|
250079|Tasty Raptor Bites|10|
250080|Breakfast Omelette|6|
250081|Clam Linguine|10|
250173|Recipe: Savory Stag Sliders|5000|
250174|Recipe: Soaring Pamplona|0|
250175|Recipe: Bat Hachee|0|
250176|Recipe: Savory Turtle Stew|0|
250177|Recipe: Flank au Poivre|0|
250178|Recipe: Bear Bruscitti|0|
250179|Recipe: Steaming Stag Steak|25000|
250180|Recipe: Swiftstrike Steak|0|
250181|Recipe: Raging Raptor Ribs|0|
250182|Recipe: Bear Brisket|0|
250183|Recipe: Prehistoric Pulled Raptor|0|
250184|Recipe: Raptor Rouladen|0|
250185|Recipe: Twice-Spiced Raptor Slice|0|
250186|Recipe: Giant Scrambled Eggs|0|
250187|Recipe: Tasty Raptor Bites|0|
250188|Recipe: Breakfast Omelette|0|
250189|Recipe: Clam Linguine|0|
250327|Potion of Predatory Senses|100|
250328|Elixir of Cunning|125|
250329|Elixir of the Phalanx|125|
250330|Minor Cleric's Elixir|25|
250331|Lesser Cleric's Elixir|50|
250332|Cleric's Elixir|75|
250333|Greater Cleric's Elixir|100|
250334|Elixir of Fortitude|75|
250335|Elixir of Greater Fortitude|100|
250336|Elixir of Wicked Regeneration|125|
250337|Elixir of the Owl|125|
250338|Elixir of Sages|125|
250339|Minor Mageblood Elixir|25|
250340|Lesser Mageblood Elixir|50|
250341|Greater Mageblood Elixir|100|
250342|Lesser Arcane Elixir|50|
250343|Elixir of Nature Power|125|
250344|Elixir of Minor Spirit|25|
250345|Elixir of Lesser Spirit|50|
250346|Elixir of Spirit|75|
250347|Elixir of Greater Spirit|100|
250348|Elixir of the Whale|125|
250349|Elixir of Strength|75|
250350|Elixir of Ferocity|125|
250351|Elixir of the Grizzly|125|
250353|Elixir of Lesser Intellect|50|
250354|Elixir of Intellect|75|
250363|Recipe: Potion of Predatory Senses|0|
250364|Recipe: Elixir of Cunning|1375|
250365|Recipe: Elixir of the Phalanx|1250|
250366|Recipe: Minor Cleric's Elixir|0|
250367|Recipe: Lesser Cleric's Elixir|475|
250368|Recipe: Cleric's Elixir|0|
250369|Recipe: Greater Cleric's Elixir|975|
250370|Recipe: Elixir of Fortitude|0|
250371|Recipe: Elixir of Greater Fortitude|1000|
250372|Recipe: Elixir of Wicked Regeneration|1425|
250373|Recipe: Elixir of the Owl|1400|
250374|Recipe: Elixir of Sages|1375|
250375|Recipe: Minor Mageblood Elixir|0|
250376|Recipe: Lesser Mageblood Elixir|375|
250377|Recipe: Greater Mageblood Elixir|875|
250378|Recipe: Lesser Arcane Elixir|600|
250379|Recipe: Elixir of Nature Power|1425|
250380|Recipe: Elixir of Minor Spirit|0|
250381|Recipe: Elixir of Lesser Spirit|325|
250382|Recipe: Elixir of Spirit|0|
250383|Recipe: Elixir of Greater Spirit|825|
250384|Recipe: Elixir of the Whale|1375|
250385|Recipe: Elixir of Strength|0|
250386|Recipe: Elixir of Ferocity|1375|
250387|Recipe: Elixir of the Grizzly|1500|
250388|Recipe: Elixir of Lesser Intellect|475|
250389|Recipe: Elixir of Intellect|0|
250482|Glowing Copper Boots|207|
250483|Sterling Silver Boots|1267|
250484|Sterling Silver Leggings|1908|
250485|Sterling Silver Gauntlet|957|
250486|Sterling Silver Shoulders|490|
250487|Sterling Silver Breastplate|485|
250488|Veteran's Chain Shirt|488|
250489|Guard's Chain Shirt|493|
250490|Protector's Chain Shirt|503|
250491|Acolyte's Chain Shirt|503|
250492|Crusader's Chain Shirt|498|
250493|Veteran's Chain Leggings|965|
250494|Guard's Chain Leggings|984|
250495|Protector's Chain Leggings|965|
250496|Acolyte's Chain Leggings|965|
250497|Crusader's Chain Leggings|1004|
250498|Veteran's Chain Helm|1274|
250499|Guard's Chain Helm|1262|
250500|Protector's Chain Helm|1274|
250501|Acolyte's Chain Helm|1262|
250502|Crusader's Chain Helm|1274|
250503|Veteran's Boots|1054|
250504|Guard's Boots|1057|
250505|Protector's Boots|1061|
250506|Acolyte's Boots|1065|
250507|Crusader's Boots|1069|
250508|Veteran's Gloves|487|
250509|Guard's Gloves|489|
250510|Protector's Gloves|504|
250511|Acolyte's Gloves|506|
250512|Crusader's Gloves|508|
250513|Veteran's Chain Belt|335|
250514|Guard's Chain Belt|336|
250515|Protector's Chain Belt|337|
250516|Acolyte's Chain Belt|339|
250517|Crusader's Chain Belt|340|
250518|Veteran's Silvered Chain Shirt|2464|
250519|Guard's Silvered Chain Shirt|2473|
250520|Protector's Silvered Chain Shirt|2482|
250521|Acolyte's Silvered Chain Shirt|2491|
250522|Crusader's Silvered Chain Shirt|2500|
250523|Veteran's Silvered Chain Leggings|3340|
250524|Guard's Silvered Chain Leggings|3352|
250525|Protector's Silvered Chain Leggings|3363|
250526|Acolyte's Silvered Chain Leggings|3137|
250527|Crusader's Silvered Chain Leggings|3149|
250528|Veteran's Silvered Chain Helm|1439|
250529|Guard's Silvered Chain Helm|1444|
250530|Protector's Silvered Chain Helm|1450|
250531|Acolyte's Silvered Chain Helm|1455|
250532|Crusader's Silvered Chain Helm|1460|
250533|Hard Gold Cuirass|3929|
250534|Hard Gold Boots|3268|
250535|Hard Gold Bracers|2634|
250536|Hard Gold Leggings|5711|
250537|Hard Gold Coif|5036|
250538|Hard Gold Gauntlet|3354|
250539|Hard Gold Pauldrons|5073|
250540|Shining Mithril Breastplate|11586|
250541|Shining Mithril Pauldrons|8704|
250542|Shining Mithril Boots|8110|
250543|Shining Mithril Helm|10255|
250544|Shining Mithril Pants|14716|
250545|Shining Mithril Gauntlet|7428|
250546|Officer's Boots|4966|
250547|Sentinel's Boots|5016|
250548|Warder's Boots|5016|
250549|Prefect's Boots|5016|
250550|Justicar's Boots|5016|
250551|Officer's Gloves|6687|
250552|Sentinel's Gloves|6620|
250553|Warder's Gloves|6620|
250554|Prefect's Gloves|6620|
250555|Justicar's Gloves|6754|
250556|Officer's Belt|1378|
250557|Sentinel's Belt|1337|
250558|Warder's Belt|1378|
250559|Prefect's Belt|1392|
250560|Justicar's Belt|1365|
250561|Officer's Sabatons|15856|
250562|Sentinel's Sabatons|15918|
250563|Warder's Sabatons|15979|
250564|Prefect's Sabatons|16041|
250565|Justicar's Sabatons|16101|
250566|Officer's Gauntlet|3850|
250567|Sentinel's Gauntlet|3864|
250568|Warder's Gauntlet|3878|
250569|Prefect's Gauntlet|3893|
250570|Justicar's Gauntlet|3908|
250571|Officer's Waistguard|13177|
250572|Sentinel's Waistguard|13225|
250573|Warder's Waistguard|13274|
250574|Prefect's Waistguard|13677|
250575|Justicar's Waistguard|13726|
250576|Officer's Pauldrons|12276|
250577|Sentinel's Pauldrons|12320|
250578|Warder's Pauldrons|12364|
250579|Prefect's Pauldrons|12408|
250580|Justicar's Pauldrons|12450|
250581|Officer's Wristguards|9390|
250582|Sentinel's Wristguards|9426|
250583|Warder's Wristguards|9462|
250584|Prefect's Wristguards|9498|
250585|Justicar's Wristguards|9535|
250586|Blessed Plate Pauldrons|13467|
250587|Blessed Plate Boots|13517|
250588|Blessed Plate Gauntlet|10241|
250589|Imperial Plate Gauntlets|12244|
250590|Blessed Plate Bracers|12621|
250591|Blessed Plate Leggings|28034|
250592|Blessed Plate Belt|14148|
250593|Blessed Plate Helm|22196|
250594|Blessed Plate Chest|31247|
250595|Enriched Thorium Breastplate|39509|
250596|Enriched Thorium Leggings|41634|
250597|Enriched Thorium Helm|31277|
250598|Champion's Legplates|50706|
250599|Stalwart Helm|38092|
250600|Martyr's Legplates|51067|
250601|Breastplate of Salvation|46368|
250602|Brass Knuckles|1562|
250603|Bronze Dory|488|
250604|Iron Fists|4754|
250605|Steel Spear|2501|
250606|Iron Morningstar|9416|
250607|Mithril Shortsword|11906|
250608|Mithril Warhammer|4356|
250609|Mithril Claws|4079|
250610|Mithril Claymore|20470|
250611|Mithril Stiletto|4133|
250612|Charged Mithril Battleaxe|10273|
250613|Thorium Greatmace|48384|
250614|Thorium Cestus|38843|
250615|Thorium Poleaxe|54752|
250616|Bold Dirk|40772|
250617|Stormcarver|74598|
250618|Bagh Nakh|59891|
250619|Legionite Glaive|75130|
250620|Gemmed Copper Boots|203|
250621|Strange Copper Boots|191|
250932|Minor Spellblasting Potion|1|
250933|Lesser Spellblasting Potion|25|
250934|Spellblasting Potion|25|
250935|Greater Spellblasting Potion|1|
250936|Superior Spellblasting Potion|1|
250937|Major Spellblasting Potion|1|
250938|Minor Frenzy Potion|1|
250939|Lesser Frenzy Potion|1|
250940|Frenzy Potion|1|
250941|Greater Frenzy Potion|1|
250942|Superior Frenzy Potion|1|
250943|Major Frenzy Potion|1|
250944|Minor Mender's Potion|1|
250945|Lesser Mender's Potion|1|
250946|Mender's Potion|1|
250947|Greater Mender's Potion|1|
250948|Superior Mender's Potion|1|
250949|Major Mender's Potion|1|
250950|Potion of Venomous Blood|1|
250951|Caustic Smog Potion|1|
250953|Dragonfire Potion|1|
250954|Potion of Elemental Purging|1|
250955|Potion of Beast Slaying|1|
250976|Recipe: Minor Spellblasting Potion|100|
250977|Recipe: Lesser Spellblasting Potion|0|
250978|Recipe: Spellblasting Potion|675|
250979|Recipe: Greater Spellblasting Potion|0|
250980|Recipe: Superior Spellblasting Potion|0|
250981|Recipe: Major Spellblasting Potion|1425|
250982|Recipe: Minor Frenzy Potion|0|
250983|Recipe: Lesser Frenzy Potion|0|
250984|Recipe: Frenzy Potion|700|
250985|Recipe: Greater Frenzy Potion|0|
250986|Recipe: Superior Frenzy Potion|0|
250987|Recipe: Major Frenzy Potion|1450|
250988|Recipe: Minor Mender's Potion|0|
250989|Recipe: Lesser Mender's Potion|0|
250990|Recipe: Mender's Potion|650|
250991|Recipe: Greater Mender's Potion|2500|
250992|Recipe: Superior Mender's Potion|0|
250993|Recipe: Major Mender's Potion|1400|
250994|Recipe: Potion of Venomous Blood|1375|
250995|Recipe: Caustic Smog Potion|1325|
250997|Recipe: Dragonfire Potion|1225|
250998|Recipe: Potion of Elemental Purging|1400|
250999|Recipe: Potion of Beast Slaying|2500|
251290|Legionite Bar|5000|
251291|Heavy Thorium Bar|1500|
251332|Plans: Gemmed Copper Boots|25|
251333|Plans: Strange Copper Boots|25|
251334|Plans: Glowing Copper Boots|25|
251335|Plans: Sterling Silver Boots|300|
251336|Plans: Sterling Silver Leggings|300|
251337|Plans: Sterling Silver Gauntlet|300|
251338|Plans: Sterling Silver Shoulders|450|
251339|Plans: Sterling Silver Breastplate|500|
251340|Plans: Veteran's Chain Shirt|150|
251341|Plans: Guard's Chain Shirt|150|
251342|Plans: Protector's Chain Shirt|150|
251343|Plans: Acolyte's Chain Shirt|150|
251344|Plans: Crusader's Chain Shirt|150|
251345|Plans: Veteran's Chain Leggings|300|
251346|Plans: Guard's Chain Leggings|300|
251347|Plans: Protector's Chain Leggings|300|
251348|Plans: Acolyte's Chain Leggings|300|
251349|Plans: Crusader's Chain Leggings|300|
251350|Plans: Veteran's Chain Helm|500|
251351|Plans: Guard's Chain Helm|500|
251352|Plans: Protector's Chain Helm|500|
251353|Plans: Acolyte's Chain Helm|500|
251354|Plans: Crusader's Chain Helm|500|
251355|Plans: Veteran's Boots|425|
251356|Plans: Guard's Boots|425|
251357|Plans: Protector's Boots|425|
251358|Plans: Acolyte's Boots|425|
251359|Plans: Crusader's Boots|425|
251360|Plans: Veteran's Gloves|400|
251361|Plans: Guard's Gloves|400|
251362|Plans: Protector's Gloves|400|
251363|Plans: Acolyte's Gloves|400|
251364|Plans: Crusader's Gloves|400|
251365|Plans: Veteran's Chain Belt|225|
251366|Plans: Guard's Chain Belt|225|
251367|Plans: Protector's Chain Belt|225|
251368|Plans: Acolyte's Chain Belt|225|
251369|Plans: Crusader's Chain Belt|225|
251370|Plans: Veteran's Silvered Chain Shirt|550|
251371|Plans: Guard's Silvered Chain Shirt|550|
251372|Plans: Protector's Silvered Chain Shirt|550|
251373|Plans: Acolyte's Silvered Chain Shirt|550|
251374|Plans: Crusader's Silvered Chain Shirt|550|
251375|Plans: Veteran's Silvered Chain Leggings|625|
251376|Plans: Guard's Silvered Chain Leggings|625|
251377|Plans: Protector's Silvered Chain Leggings|625|
251378|Plans: Acolyte's Silvered Chain Leggings|625|
251379|Plans: Crusader's Silvered Chain Leggings|625|
251380|Plans: Veteran's Silvered Chain Helm|475|
251381|Plans: Guard's Silvered Chain Helm|475|
251382|Plans: Protector's Silvered Chain Helm|475|
251383|Plans: Acolyte's Silvered Chain Helm|475|
251384|Plans: Crusader's Silvered Chain Helm|475|
251385|Plans: Hard Gold Cuirass|800|
251386|Plans: Hard Gold Boots|850|
251387|Plans: Hard Gold Bracers|900|
251388|Plans: Hard Gold Leggings|950|
251389|Plans: Hard Gold Coif|1250|
251390|Plans: Hard Gold Gauntlet|1250|
251391|Plans: Hard Gold Pauldrons|1250|
251392|Plans: Shining Mithril Breastplate|2000|
251393|Plans: Shining Mithril Pauldrons|2000|
251394|Plans: Shining Mithril Boots|2000|
251395|Plans: Shining Mithril Helm|2500|
251396|Plans: Shining Mithril Pants|2500|
251397|Plans: Shining Mithril Gauntlet|2500|
251398|Plans: Officer's Boots|2000|
251399|Plans: Sentinel's Boots|2000|
251400|Plans: Warder's Boots|2000|
251401|Plans: Prefect's Boots|2000|
251402|Plans: Justicar's Boots|2000|
251403|Plans: Officer's Gloves|4000|
251404|Plans: Sentinel's Gloves|4000|
251405|Plans: Warder's Gloves|4000|
251406|Plans: Prefect's Gloves|4000|
251407|Plans: Justicar's Gloves|4000|
251408|Plans: Officer's Belt|850|
251409|Plans: Sentinel's Belt|850|
251410|Plans: Warder's Belt|850|
251411|Plans: Prefect's Belt|850|
251412|Plans: Justicar's Belt|850|
251413|Plans: Officer's Sabatons|1200|
251414|Plans: Sentinel's Sabatons|1200|
251415|Plans: Warder's Sabatons|1200|
251416|Plans: Prefect's Sabatons|1200|
251417|Plans: Justicar's Sabatons|1200|
251418|Plans: Officer's Gauntlet|875|
251419|Plans: Sentinel's Gauntlet|875|
251420|Plans: Warder's Gauntlet|875|
251421|Plans: Prefect's Gauntlet|875|
251422|Plans: Justicar's Gauntlet|875|
251423|Plans: Officer's Waistguard|1250|
251424|Plans: Sentinel's Waistguard|1250|
251425|Plans: Warder's Waistguard|1250|
251426|Plans: Prefect's Waistguard|1250|
251427|Plans: Justicar's Waistguard|1250|
251428|Plans: Officer's Pauldrons|1050|
251429|Plans: Sentinel's Pauldrons|1050|
251430|Plans: Warder's Pauldrons|1050|
251431|Plans: Prefect's Pauldrons|1050|
251432|Plans: Justicar's Pauldrons|1050|
251433|Plans: Officer's Wristguard|1125|
251434|Plans: Sentinel's Wristguard|1125|
251435|Plans: Warder's Wristguard|1125|
251436|Plans: Prefect's Wristguard|1125|
251437|Plans: Justicar's Wristguards|1125|
251438|Plans: Blessed Plate Pauldrons|3000|
251439|Plans: Blessed Plate Boots|3000|
251440|Plans: Blessed Plate Gauntlet|4000|
251441|Plans: Imperial Plate Gauntlets|4000|
251442|Plans: Blessed Plate Bracers|4000|
251443|Plans: Blessed Plate Leggings|4000|
251444|Plans: Blessed Plate Belt|4000|
251445|Plans: Blessed Plate Helm|5000|
251446|Plans: Blessed Plate Chest|5000|
251447|Plans: Enriched Thorium Breastplate|1500|
251448|Plans: Enriched Thorium Leggings|1500|
251449|Plans: Enriched Thorium Helm|1500|
251450|Plans: Champion's Legplates|5000|
251451|Plans: Stalwart Helm|5000|
251452|Plans: Martyr's Legplates|5000|
251453|Plans: Breastplate of Salvation|5000|
251454|Plans: Brass Knuckles|300|
251455|Plans: Bronze Dory|400|
251456|Plans: Iron Fists|750|
251457|Plans: Steel Spear|1100|
251458|Plans: Iron Morningstar|1200|
251459|Plans: Mithril Shortsword|1250|
251460|Plans: Mithril Warhammer|1500|
251461|Plans: Mithril Claws|2000|
251462|Plans: Mithril Claymore|2000|
251463|Plans: Mithril Stiletto|2500|
251464|Plans: Charged Mithril Battleaxe|2500|
251465|Plans: Thorium Greatmace|1250|
251466|Plans: Thorium Cestus|1250|
251467|Plans: Thorium Poleaxe|5000|
251468|Plans: Bold Dirk|25000|
251469|Plans: Stormcarver|20000|
251470|Plans: Bagh Nakh|20000|
251471|Plans: Legionite Glaive|1500|
251524|Whimsyfin|4|
251525|Savory Whimsyfin Delight|5|
251526|Recipe: Savory Whimsyfin Delight|115|
252424|Black Whelp Slippers|150|
252425|Dark Leather Boots|157|
252426|Murloc Scale Shoes|158|
252427|Moonglow Boots|158|
252428|Brawler's Leather Belt|0|
252429|Trapper's Leather Belt|0|
252430|Defender's Leather Belt|0|
252431|Totemic Leather Belt|0|
252432|Stormrider's Leather Belt|0|
252433|Wisdom's Leather Belt|0|
252434|Defender's Leather Armor|430|
252435|Totemic Leather Armor|426|
252436|Mystic Medium Armor Kit|0|
252437|Forceful Medium Armor Kit|0|
252439|Brawler's Leather Boots|0|
252440|Trapper's Leather Boots|0|
252441|Defender's Leather Boots|0|
252442|Totemic Leather Boots|0|
252443|Stormrider's Leather Boots|0|
252444|Wisdom's Leather Boots|0|
252445|Defender's Leather Pants|834|
252446|Totemic Leather Pants|843|
252447|Defender's Leather Hood|0|
252448|Totemic Leather Hood|0|
252449|Hillman's Leather Boots|0|
252450|Defender's Leather Tunic|0|
252451|Totemic Leather Tunic|0|
252452|Mystic Heavy Armor Kit|0|
252453|Forceful Heavy Armor Kit|0|
252455|Defender's Leather Helm|1038|
252456|Totemic Leather Helm|1049|
252457|Defender's Leather Kilt|0|
252458|Totemic Leather Leggings|0|
252459|Prowler's Leather Belt|1073|
252460|Warden's Leather Belt|1073|
252461|Skirmisher's Leather Belt|1073|
252462|Mystic Thick Armor Kit|0|
252463|Forceful Thick Armor Kit|0|
252465|Prowler's Leather Shoes|3759|
252466|Warden's Leather Shoes|3684|
252467|Blue Suede Shoes|0|
252468|Prowler's Leather Boots|0|
252469|Skulker's Leather Boots|0|
252470|Warden's Leather Boots|0|
252471|Skycaller's Leather Boots|0|
252472|Mender's Leather Boots|0|
252473|Prowler's Leather Waistguard|0|
252474|Skulker's Leather Waistguard|0|
252475|Warden's Leather Waistguard|0|
252476|Skycaller's Leather Waistguard|0|
252477|Mender's Leather Waistguard|0|
252478|Blue Suede Pants|0|
252479|Wicked Leather Boots|0|
252480|Blue Suede Armor|0|
252481|Blue Suede Belt|0|
252482|Blue Suede Hat|0|
252483|Dawn Armor|0|
252484|Timbermaw Tunic|0|
252485|Warbear Helm|0|
252486|Ironfeather Leggings|0|
252487|Mystic Rugged Armor Kit|0|
252488|Forceful Rugged Armor Kit|0|
252490|Brawler's Leather Armor|426|
252491|Trapper's Leather Armor|426|
252492|Stormrider's Leather Armor|426|
252493|Wisdom's Leather Armor|434|
252494|Brawler's Leather Gloves|0|
252495|Trapper's Leather Gloves|0|
252496|Defender's Leather Gloves|0|
252497|Totemic Leather Gloves|0|
252498|Stormrider's Leather Gloves|0|
252499|Wisdom's Leather Gloves|0|
252500|Brawler's Leather Pants|868|
252501|Trapper's Leather Pants|834|
252502|Stormrider's Leather Pants|834|
252503|Wisdom's Leather Pants|868|
252504|Brawler's Leather Hood|0|
252505|Trapper's Leather Hood|0|
252506|Stormrider's Leather Hood|0|
252507|Wisdom's Leather Hood|0|
252508|Brawler's Leather Tunic|0|
252509|Trapper's Leather Tunic|0|
252510|Stormrider's Leather Tunic|0|
252511|Wisdom's Leather Tunic|0|
252512|Brawler's Leather Helm|1008|
252513|Trapper's Leather Helm|1008|
252514|Stormrider's Leather Helm|1018|
252515|Wisdom's Leather Helm|1049|
252516|Brawler's Leather Legguards|0|
252517|Trapper's Leather Legguards|0|
252518|Stormrider's Leather Kilt|0|
252519|Wisdom's Leather Leggings|0|
252520|Skulker's Leather Belt|1095|
252521|Stalker's Leather Belt|1063|
252522|Skycaller's Leather Belt|1084|
252523|Mender's Leather Belt|1052|
252524|Prowler's Leather Gloves|0|
252525|Skulker's Leather Gloves|0|
252526|Stalker's Leather Gloves|0|
252527|Warden's Leather Gloves|0|
252528|Skirmisher's Leather Gloves|0|
252529|Skycaller's Leather Gloves|0|
252530|Mender's Leather Gloves|0|
252531|Skulker's Leather Shoes|3721|
252532|Skycaller's Leather Shoes|3684|
252533|Mender's Leather Shoes|3721|
252534|Prowler's Leather Shoulders|0|
252535|Skulker's Leather Shoulder|0|
252536|Warden's Leather Shoulders|0|
252537|Skycaller's Leather Shoulders|0|
252538|Mender's Leather Shoulders|0|
252539|Prowler's Leather Bracers|0|
252540|Skulker's Leather Bracers|0|
252541|Warden's Leather Bracers|0|
252542|Skycaller's Leather Bracers|0|
252543|Mender's Leather Bracers|0|
252544|Tooled Leather Belt|0|
252545|Tooled Leather Boots|0|
252546|Blue Suede Gloves|0|
252547|Prowler's Leather Gauntlets|5049|
252548|Skulker's Leather Gauntlets|4901|
252549|Warden's Leather Gauntlets|4901|
252550|Skycaller's Leather Gauntlets|4851|
252551|Mender's Leather Gauntlets|5000|
252552|Tooled Leather Armor|0|
252553|Tooled Leather Gauntlets|0|
252554|Blue Suede Shoulders|0|
252555|Tooled Leather Crown|0|
252556|Wicked Leather Shoulders|0|
252557|Tooled Leather Bracers|0|
252558|Tooled Leather Epaulets|0|
252559|Blue Suede Bracers|0|
252560|Tooled Leather Pants|0|
252561|Living Crown|0|
252562|Stalker's Mail Boots|4430|
252563|Skycaller's Mail Boots|4387|
252564|Skirmisher's Mail Boots|4256|
252565|Mender's Mail Boots|4300|
252566|Stalker's Mail Shoulders|0|
252567|Skycaller's Mail Shoulders|0|
252568|Skirmisher's Mail Shoulders|0|
252569|Mender's Mail Shoulders|0|
252570|Stalker's Mail Bracers|0|
252571|Skycaller's Mail Bracers|0|
252572|Skirmisher's Mail Bracers|0|
252573|Mender's Mail Bracers|0|
252574|Supple Scorpid Boots|0|
252575|Charged Scorpid Belt|0|
252576|Stalker's Mail Sabatons|0|
252577|Skycaller's Mail Sabatons|0|
252578|Skirmisher's Mail Sabatons|0|
252579|Mender's Mail Sabatons|0|
252580|Supple Scorpid Leggings|0|
252581|Charged Scorpid Helm|0|
252582|Supple Scorpid Bracers|0|
252583|Charged Scorpid Shoulders|0|
252584|Stalker's Mail Gauntlets|5866|
252585|Skycaller's Mail Gauntlets|5866|
252586|Skirmisher's Mail Gauntlets|5866|
252587|Mender's Mail Gauntlets|5808|
252588|Stalker's Mail Belt|0|
252589|Skycaller's Mail Belt|0|
252590|Skirmisher's Mail Belt|0|
252591|Mender's Mail Belt|0|
252592|Supple Scorpid Shoulders|0|
252593|Charged Scorpid Bracers|0|
252594|Heavy Scorpid Boots|0|
252595|Supple Scorpid Belt|0|
252596|Charged Scorpid Gauntlets|0|
252597|Supple Scorpid Helm|0|
252598|Charged Scorpid Vest|0|
252599|Supple Scorpid Vest|0|
252600|Charged Scorpid Leggings|0|
252601|Supple Scorpid Sabatons|0|
252602|Charged Scorpid Boots|0|
252603|Red Dragonscale Leggings|0|
252604|Blue Dragonscale Helm|0|
252605|Black Dragonscale Helm|0|
252606|Pristine Scorpid Leggings|0|
252761|Pattern: Black Whelp Slippers|125|
252762|Pattern: Dark Leather Boots|125|
252763|Pattern: Murloc Scale Shoes|125|
252764|Pattern: Moonglow Boots|125|
252765|Pattern: Brawler's Leather Belt|300|
252766|Pattern: Trapper's Leather Belt|300|
252767|Pattern: Defender's Leather Belt|300|
252768|Pattern: Totemic Leather Belt|300|
252769|Pattern: Stormrider's Leather Belt|300|
252770|Pattern: Wisdom's Leather Belt|300|
252771|Pattern: Brawler's Leather Armor|350|
252772|Pattern: Trapper's Leather Armor|350|
252773|Pattern: Defender's Leather Armor|350|
252774|Pattern: Totemic Leather Armor|350|
252775|Pattern: Stormrider's Leather Armor|350|
252776|Pattern: Wisdom's Leather Armor|350|
252777|Pattern: Brawler's Leather Gloves|375|
252778|Pattern: Trapper's Leather Gloves|375|
252779|Pattern: Defender's Leather Gloves|375|
252780|Pattern: Totemic Leather Gloves|375|
252781|Pattern: Stormrider's Leather Gloves|375|
252782|Pattern: Wisdom's Leather Gloves|375|
252783|Pattern: Mystic Medium Armor Kit|125|500
252784|Pattern: Forceful Medium Armor Kit|125|500
252786|Pattern: Brawler's Leather Boots|425|
252787|Pattern: Trapper's Leather Boots|425|
252788|Pattern: Defender's Leather Boots|425|
252789|Pattern: Totemic Leather Boots|425|
252790|Pattern: Stormrider's Leather Boots|425|
252791|Pattern: Wisdom's Leather Boots|425|
252792|Pattern: Brawler's Leather Pants|400|
252793|Pattern: Trapper's Leather Pants|400|
252794|Pattern: Defender's Leather Pants|400|
252795|Pattern: Totemic Leather Pants|400|
252796|Pattern: Stormrider's Leather Pants|400|
252797|Pattern: Wisdom's Leather Pants|400|
252798|Pattern: Brawler's Leather Hood|500|
252799|Pattern: Trapper's Leather Hood|500|
252800|Pattern: Defender's Leather Hood|500|
252801|Pattern: Totemic Leather Hood|500|
252802|Pattern: Stormrider's Leather Hood|500|
252803|Pattern: Wisdom's Leather Hood|500|
252804|Pattern: Hillman's Leather Boots|500|
252805|Pattern: Brawler's Leather Tunic|550|
252806|Pattern: Trapper's Leather Tunic|550|
252807|Pattern: Defender's Leather Tunic|550|
252808|Pattern: Totemic Leather Tunic|550|
252809|Pattern: Stormrider's Leather Tunic|550|
252810|Pattern: Wisdom's Leather Tunic|550|
252811|Pattern: Mystic Heavy Armor Kit|500|
252812|Pattern: Forceful Heavy Armor Kit|500|
252814|Pattern: Brawler's Leather Helm|500|
252815|Pattern: Trapper's Leather Helm|500|
252816|Pattern: Defender's Leather Helm|500|
252817|Pattern: Totemic Leather Helm|500|
252818|Pattern: Stormrider's Leather Helm|500|
252819|Pattern: Wisdom's Leather Helm|500|
252820|Pattern: Brawler's Leather Legguards|625|
252821|Pattern: Trapper's Leather Legguards|625|
252822|Pattern: Defender's Leather Kilt|625|
252823|Pattern: Totemic Leather Leggings|625|
252824|Pattern: Stormrider's Leather Kilt|625|
252825|Pattern: Wisdom's Leather Leggings|625|
252826|Pattern: Prowler's Leather Belt|500|
252827|Pattern: Skulker's Leather Belt|500|
252828|Pattern: Stalker's Leather Belt|500|
252829|Pattern: Warden's Leather Belt|500|
252830|Pattern: Skirmisher's Leather Belt|500|
252831|Pattern: Skycaller's Leather Belt|500|
252832|Pattern: Mender's Leather Belt|500|
252833|Pattern: Mystic Thick Armor Kit|875|
252834|Pattern: Forceful Thick Armor Kit|925|
252836|Pattern: Prowler's Leather Gloves|875|
252837|Pattern: Skulker's Leather Gloves|875|
252838|Pattern: Stalker's Leather Gloves|875|
252839|Pattern: Warden's Leather Gloves|875|
252840|Pattern: Skirmisher's Leather Gloves|875|
252841|Pattern: Skycaller's Leather Gloves|875|
252842|Pattern: Mender's Leather Gloves|875|
252843|Pattern: Prowler's Leather Shoes|1125|
252844|Pattern: Skulker's Leather Shoes|1125|
252845|Pattern: Warden's Leather Shoes|1125|
252846|Pattern: Skycaller's Leather Shoes|1125|
252847|Pattern: Mender's Leather Shoes|1125|
252848|Pattern: Prowler's Leather Shoulders|1050|
252849|Pattern: Skulker's Leather Shoulder|1050|
252850|Pattern: Warden's Leather Shoulders|1050|
252851|Pattern: Skycaller's Leather Shoulders|1050|
252852|Pattern: Mender's Leather Shoulders|1050|
252853|Pattern: Prowler's Leather Bracers|1125|
252854|Pattern: Skulker's Leather Bracers|1125|
252855|Pattern: Warden's Leather Bracers|1125|
252856|Pattern: Skycaller's Leather Bracers|1125|
252857|Pattern: Mender's Leather Bracers|1125|
252858|Pattern: Tooled Leather Belt|3000|
252859|Pattern: Blue Suede Shoes|3000|
252860|Pattern: Prowler's Leather Boots|1175|
252861|Pattern: Skulker's Leather Boots|1175|
252862|Pattern: Warden's Leather Boots|1175|
252863|Pattern: Skycaller's Leather Boots|1175|
252864|Pattern: Mender's Leather Boots|1175|
252865|Pattern: Tooled Leather Boots|3000|
252866|Pattern: Blue Suede Gloves|3000|
252867|Pattern: Prowler's Leather Gauntlets|4000|
252868|Pattern: Skulker's Leather Gauntlets|4000|
252869|Pattern: Warden's Leather Gauntlets|4000|
252870|Pattern: Skycaller's Leather Gauntlets|4000|
252871|Pattern: Mender's Leather Gauntlets|4000|
252872|Pattern: Prowler's Leather Waistguard|1250|
252873|Pattern: Skulker's Leather Waistguard|1250|
252874|Pattern: Warden's Leather Waistguard|1250|
252875|Pattern: Skycaller's Leather Waistguard|1250|
252876|Pattern: Mender's Leather Waistguard|1250|
252877|Pattern: Tooled Leather Armor|25000|
252878|Pattern: Blue Suede Pants|5000|
252879|Pattern: Wicked Leather Boots|5000|
252880|Pattern: Tooled Leather Gauntlets|5000|
252881|Pattern: Blue Suede Shoulders|5000|
252882|Pattern: Tooled Leather Crown|5500|
252883|Pattern: Blue Suede Armor|5500|
252884|Pattern: Wicked Leather Shoulders|6250|
252885|Pattern: Tooled Leather Bracers|6250|
252886|Pattern: Blue Suede Belt|6250|
252887|Pattern: Tooled Leather Epaulets|7500|
252888|Pattern: Blue Suede Bracers|7500|
252889|Pattern: Tooled Leather Pants|7500|
252890|Pattern: Blue Suede Hat|7500|
252891|Pattern: Living Crown|7500|
252892|Pattern: Dawn Armor|7500|
252893|Pattern: Timbermaw Tunic|7500|
252894|Pattern: Warbear Helm|7500|
252895|Pattern: Ironfeather Leggings|7500|
252896|Pattern: Stalker's Mail Boots|1125|
252897|Pattern: Skycaller's Mail Boots|1125|
252898|Pattern: Skirmisher's Mail Boots|1125|
252899|Pattern: Mender's Mail Boots|1125|
252900|Pattern: Stalker's Mail Shoulders|1050|
252901|Pattern: Skycaller's Mail Shoulders|1050|
252902|Pattern: Skirmisher's Mail Shoulders|1050|
252903|Pattern: Mender's Mail Shoulders|1050|
252904|Pattern: Stalker's Mail Bracers|1125|
252905|Pattern: Skycaller's Mail Bracers|1125|
252906|Pattern: Skirmisher's Mail Bracers|1125|
252907|Pattern: Mender's Mail Bracers|1125|
252908|Pattern: Supple Scorpid Boots|3000|
252909|Pattern: Charged Scorpid Belt|3000|
252910|Pattern: Stalker's Mail Sabatons|1175|
252911|Pattern: Skycaller's Mail Sabatons|1175|
252912|Pattern: Skirmisher's Mail Sabatons|1175|
252913|Pattern: Mender's Mail Sabatons|1175|
252914|Pattern: Supple Scorpid Leggings|3000|
252915|Pattern: Charged Scorpid Helm|3000|
252916|Pattern: Supple Scorpid Bracers|4000|
252917|Pattern: Charged Scorpid Shoulders|4000|
252918|Pattern: Stalker's Mail Gauntlets|4000|
252919|Pattern: Skycaller's Mail Gauntlets|4000|
252920|Pattern: Skirmisher's Mail Gauntlets|4000|
252921|Pattern: Mender's Mail Gauntlets|4000|
252922|Pattern: Stalker's Mail Belt|1250|
252923|Pattern: Skycaller's Mail Belt|1250|
252924|Pattern: Skirmisher's Mail Belt|1250|
252925|Pattern: Mender's Mail Belt|1250|
252926|Pattern: Supple Scorpid Shoulders|5000|
252927|Pattern: Charged Scorpid Bracers|5000|
252928|Pattern: Heavy Scorpid Boots|5000|
252929|Pattern: Supple Scorpid Belt|5000|
252930|Pattern: Charged Scorpid Gauntlets|5000|
252931|Pattern: Supple Scorpid Helm|5000|
252932|Pattern: Charged Scorpid Vest|5000|
252933|Pattern: Supple Scorpid Vest|25000|
252934|Pattern: Charged Scorpid Leggings|6250|
252935|Pattern: Supple Scorpid Sabatons|7500|
252936|Pattern: Charged Scorpid Boots|7500|
252937|Pattern: Red Dragonscale Leggings|7500|
252938|Pattern: Blue Dragonscale Helm|7500|
252939|Pattern: Black Dragonscale Helm|7500|
252940|Pattern: Pristine Scorpid Leggings|7500|
252941|Pattern: Mystic Rugged Armor Kit|1175|
252942|Pattern: Forceful Rugged Armor Kit|1375|
253664|Linen Reagent Bag|200|
253665|Pattern: Linen Reagent Bag|30|150
253667|Woolen Reagent Bag|1250|
253668|Pattern: Woolen Reagent Bag|50|250
253885|Novice Arcanist's Sash|174|
253886|Pattern: Novice Arcanist's Sash|50|
253887|Novice Ardent's Sash|176|
253888|Pattern: Novice Ardent's Sash|50|
253889|Pristine Boots|351|
253890|Pattern: Pristine Boots|300|
253891|Silky Boots|320|
253892|Pattern: Silky Boots|300|
253893|Flame Boots|323|
253894|Pattern: Flame Boots|300|
253895|Shadow Boots|325|
253896|Pattern: Shadow Boots|300|
253897|Pearly Boots|328|
253898|Pattern: Pearly Boots|300|
253899|Shining Boots|330|
253900|Pattern: Shining Boots|300|
253901|Filigreed Pristine Gown|354|
253902|Pattern: Filigreed Pristine Gown|100|
253903|Filigreed Silky Gown|342|
253904|Pattern: Filigreed Silky Gown|100|
253905|Filigreed Flame Gown|345|
253906|Pattern: Filigreed Flame Gown|100|
253907|Filigreed Shadow Gown|347|
253908|Pattern: Filigreed Shadow Gown|100|
253909|Filigreed Pearly Gown|353|
253910|Pattern: Filigreed Pearly Gown|100|
253911|Filigreed Shining Gown|332|
253912|Pattern: Filigreed Shining Gown|100|
253913|Pristine Gloves|327|
253914|Pattern: Pristine Gloves|375|
253915|Silky Gloves|330|
253916|Pattern: Silky Gloves|375|
253917|Flame Gloves|341|
253918|Pattern: Flame Gloves|375|
253919|Shadow Gloves|344|
253920|Pattern: Shadow Gloves|375|
253921|Pearly Gloves|346|
253922|Pattern: Pearly Gloves|375|
253923|Shining Gloves|349|
253924|Pattern: Shining Gloves|375|
253925|Pristine Sash|465|
253926|Pattern: Pristine Sash|425|
253927|Silky Sash|468|
253928|Pattern: Silky Sash|425|
253929|Flame Sash|471|
253930|Pattern: Flame Sash|425|
253931|Shadow Sash|429|
253932|Pattern: Shadow Sash|425|
253933|Pearly Sash|445|
253934|Pattern: Pearly Sash|425|
253935|Shining Sash|448|
253936|Pattern: Shining Sash|425|
253937|Filigreed Pristine Leggings|658|
253938|Pattern: Filigreed Pristine Leggings|175|
253939|Filigreed Silky Leggings|650|
253940|Pattern: Filigreed Silky Leggings|175|
253941|Filigreed Flame Leggings|674|
253942|Pattern: Filigreed Flame Leggings|175|
253943|Filigreed Shadow Leggings|659|
253944|Pattern: Filigreed Shadow Leggings|175|
253945|Filigreed Pearly Leggings|684|
253946|Pattern: Filigreed Pearly Leggings|175|
253947|Filigreed Shining Leggings|682|
253948|Pattern: Filigreed Shining Leggings|175|
253949|Pristine Circlet|948|
253950|Pattern: Pristine Circlet|500|
253951|Silky Circlet|955|
253952|Pattern: Silky Circlet|500|
253953|Flame Circlet|962|
253954|Pattern: Flame Circlet|500|
253955|Shadow Circlet|970|
253956|Pattern: Shadow Circlet|500|
253957|Pearly Circlet|977|
253958|Pattern: Pearly Circlet|500|
253959|Shining Circlet|984|
253960|Pattern: Shining Circlet|500|
253961|Pristine Gown|1643|
253962|Pattern: Pristine Gown|550|
253963|Silky Gown|1655|
253964|Pattern: Silky Gown|550|
253965|Flame Gown|1548|
253966|Pattern: Flame Gown|550|
253967|Shadow Gown|1560|
253968|Pattern: Shadow Gown|550|
253969|Pearly Gown|1572|
253970|Pattern: Pearly Gown|550|
253971|Shining Gown|1584|
253972|Pattern: Shining Gown|550|
253973|Silk Reagent Bag|200|
253974|Pattern: Silk Reagent Bag|200|
253975|Filigreed Pristine Circlet|803|
253976|Pattern: Filigreed Pristine Circlet|250|
253977|Filigreed Silky Circlet|792|
253978|Pattern: Filigreed Silky Circlet|250|
253979|Filigreed Flame Circlet|806|
253980|Pattern: Filigreed Flame Circlet|250|
253981|Filigreed Shadow Circlet|837|
253982|Pattern: Filigreed Shadow Circlet|250|
253983|Filigreed Pearly Circlet|848|
253984|Pattern: Filigreed Pearly Circlet|250|
253985|Filigreed Shining Circlet|788|
253986|Pattern: Filigreed Shining Circlet|250|
253987|Pristine Leggings|2076|
253988|Pattern: Pristine Leggings|625|
253989|Silky Leggings|2092|
253990|Pattern: Silky Leggings|625|
253991|Flame Leggings|2108|
253992|Pattern: Flame Leggings|625|
253993|Shadow Leggings|2124|
253994|Pattern: Shadow Leggings|625|
253995|Pearly Leggings|2139|
253996|Pattern: Pearly Leggings|625|
253997|Shining Leggings|2155|
253998|Pattern: Shining Leggings|625|
253999|Earthen Leggings|2990|
254000|Pattern: Earthen Leggings|275|
254001|Gilded Slippers|1356|
254002|Pattern: Gilded Slippers|275|
254003|Frothing Slippers|1365|
254004|Pattern: Frothing Slippers|275|
254005|Fiery Slippers|1244|
254006|Pattern: Fiery Slippers|275|
254007|Black Slippers|1254|
254008|Pattern: Black Slippers|275|
254009|Golden Slippers|1263|
254010|Pattern: Golden Slippers|275|
254011|Radiant Slippers|1273|
254012|Pattern: Radiant Slippers|275|
254013|Earthen Silk Slippers|2351|
254014|Pattern: Earthen Silk Slippers|295|
254015|Earthen Silk Hood|2675|
254016|Pattern: Earthen Silk Hood|315|
254017|Earthen Silk Gloves|2095|
254018|Pattern: Earthen Silk Gloves|355|
254019|Earthen Silk Cuffs|2279|
254020|Pattern: Earthen Silk Cuffs|375|
254021|Gilded Handwraps|2754|
254022|Pattern: Gilded Handwraps|375|
254023|Frothing Handwraps|2773|
254024|Pattern: Frothing Handwraps|825|
254025|Fiery Handwraps|2528|
254026|Pattern: Fiery Handwraps|825|
254027|Black Handwraps|0|
254028|Pattern: Black Handwraps|825|
254029|Golden Handwraps|2567|
254030|Pattern: Golden Handwraps|825|
254031|Radiant Handwraps|2656|
254032|Pattern: Radiant Handwraps|825|
254033|Earthen Silk Shoulders|3613|
254034|Pattern: Earthen Silk Shoulders|375|
254035|Mageweave Reagent Bag|200|
254036|Pattern: Mageweave Reagent Bag|950|
254037|Gilded Cord|1995|
254038|Pattern: Gilded Cord|1500|
254039|Frothing Cord|2009|
254040|Pattern: Frothing Cord|1500|
254041|Fiery Cord|2023|
254042|Pattern: Fiery Cord|1500|
254043|Black Cord|2038|
254044|Pattern: Black Cord|1500|
254045|Golden Cord|1857|
254046|Pattern: Golden Cord|1500|
254047|Radiant Cord|1923|
254048|Pattern: Radiant Cord|1500|
254049|Nethergeld Shoulders|6779|
254050|Pattern: Nethergeld Shoulders|975|
254051|Netherfroth Shoulders|6828|
254052|Pattern: Netherfroth Shoulders|975|
254053|Netherflame Shoulders|6879|
254054|Pattern: Netherflame Shoulders|975|
254055|Netherpearl Shoulders|6928|
254056|Pattern: Netherpearl Shoulders|975|
254057|Nethershine Shoulders|6979|
254058|Pattern: Nethershine Shoulders|975|
254059|Netherlight Shoulders|7028|
254060|Pattern: Netherlight Shoulders|975|
254061|Nethergeld Cuffs|5835|
254062|Pattern: Nethergeld Cuffs|1025|
254063|Netherfroth Cuffs|5463|
254064|Pattern: Netherfroth Cuffs|1025|
254065|Netherflame Cuffs|5505|
254066|Pattern: Netherflame Cuffs|1025|
254067|Netherpearl Cuffs|5546|
254068|Pattern: Netherpearl Cuffs|1025|
254069|Nethershine Cuffs|5587|
254070|Pattern: Nethershine Cuffs|1025|
254071|Netherlight Cuffs|5628|
254072|Pattern: Netherlight Cuffs|1025|
254073|Ghostweave Cord|5359|
254074|Pattern: Ghostweave Cord|3000|
254075|Earthenweave Gloves|5398|
254076|Pattern: Earthenweave Gloves|3000|
254077|Earthenweave Cord|5437|
254078|Pattern: Earthenweave Cord|3000|
254079|Runecloth Reagent Bag|200|
254080|Pattern: Runecloth Reagent Bag|1075|
254081|Gilded Waistcord|6149|
254082|Pattern: Gilded Waistcord|1075|
254083|Frothing Waistcord|6196|
254084|Pattern: Frothing Waistcord|1075|
254085|Fiery Waistcord|6242|
254086|Pattern: Fiery Waistcord|1075|
254087|Black Waistcord|6289|
254088|Pattern: Black Waistcord|1075|
254089|Golden Waistcord|6336|
254090|Pattern: Golden Waistcord|1075|
254091|Radiant Waistcord|6383|
254092|Pattern: Radiant Waistcord|1075|
254093|Earthenweave Boots|9030|
254094|Pattern: Earthenweave Boots|3500|
254095|Gilded Gloves|3958|
254096|Pattern: Gilded Gloves|4000|
254097|Frothing Gloves|3606|
254098|Pattern: Frothing Gloves|4000|
254099|Fiery Gloves|3634|
254100|Pattern: Fiery Gloves|4000|
254101|Black Gloves|3662|
254102|Pattern: Black Gloves|4000|
254103|Golden Gloves|3690|
254104|Pattern: Golden Gloves|4000|
254105|Radiant Gloves|3717|
254106|Pattern: Radiant Gloves|4000|
254107|Gilded Sandals|11236|
254108|Pattern: Gilded Sandals|1175|
254109|Frothing Sandals|11319|
254110|Pattern: Frothing Sandals|1175|
254111|Fiery Sandals|11704|
254112|Pattern: Fiery Sandals|1175|
254113|Black Sandals|11787|
254114|Pattern: Black Sandals|1175|
254115|Golden Sandals|11870|
254116|Pattern: Golden Sandals|1175|
254117|Radiant Sandals|10816|
254118|Pattern: Radiant Sandals|1175|
254119|Earthenweave Mantle|10205|
254120|Pattern: Earthenweave Mantle|5000|
254121|Earthenweave Vest|15262|
254122|Pattern: Earthenweave Vest|6250|
254123|Runecloth Cuffs|7688|
254124|Pattern: Runecloth Cuffs|25000|
254125|Earthenweave Leggings|14756|
254126|Pattern: Earthenweave Leggings|6250|
254127|Ghostweave Mantle|12020|
254128|Pattern: Ghostweave Mantle|6250|
254129|Ghostweave Boots|12714|
254130|Pattern: Ghostweave Boots|7500|
254131|Earthenweave Cuffs|8536|
254132|Pattern: Earthenweave Cuffs|7500|
254133|Mooncloth Reagent Bag|200|
254134|Pattern: Mooncloth Reagent Bag|0|
254135|Ghostweave Hood|13637|
254136|Pattern: Ghostweave Hood|7500|
254137|Earthenweave Crown|12426|
254138|Pattern: Earthenweave Crown|7500|
254139|Bottomless Reagent Bag|200|
254140|Pattern: Bottomless Reagent Bag|7500|
254681|Pattern: Stormcloth Pants|1375|
254682|Pattern: Stormcloth Gloves|1375|
254683|Pattern: Stormcloth Vest|1500|
254684|Pattern: Stormcloth Headband|1875|
254685|Pattern: Stormcloth Shoulders|2000|
254686|Pattern: Stormcloth Boots|2125|
255007|Golem Isospring|22|
255645|Swollen Venom Sac|370|
255715|Potent Anti-Venom|125|
255716|Simple Poultice|28|
255717|Clever Poultice|62|
255718|Superior Poultice|125|
255719|Powerful Poultice|500|
255720|Woolen Tourniquet|50|
255721|Leather Tourniquet|125|
255722|Surgical Tourniquet|500|
255723|Manual: Greater Healing Potion|400|
255724|Manual: Clever Poultice|425|
255725|Manual: Superior Healing Potion|1375|
255726|Manual: Leather Tourniquet|1250|
255727|Manual: Superior Poultice|1500|
255728|Manual: Potent Anti-Venom|1600|
255729|Manual: Major Healing Potion|20000|
255730|Manual: Surgical Tourniquet|22500|
255731|Manual: Powerful Poultice|25000|
260784|SAF-T Tabs|4|
260792|SAF-T Dynamite|75|
260793|SAF-T Copper Bomb|60|
260794|EZ-Thro Wrap|150|
260795|EZ-Thro Copper Bomb XL|175|
260796|No Slip SAF-T Padding|200|
260797|SAF-T Bronze Bomb|200|
260798|SAF-T Jumbo Dynamite|350|
260799|SAF-T Bell|250|
260800|Shafety Sheep|1000|
260801|EZ-Thro Fireproof Fuse|300|
260802|EZ-Thro Bronze Mortar|2000|
260803|EZ-Thro Grenade|350|
260804|SAF-T Casing|1000|
260805|SAF-T Bomb|750|
260806|Emergency Field Cloak|5000|
260807|Compact Critter Carrier|200|
260808|EZ-Thro Tru-Trigger|1100|
260809|Tru-Trigger Frag Bomb|750|
260810|SAF-T Disposable Parachute|4696|
260811|Gnomish Army Knife|1000|
260812|Loot-A-Rang|2000|
260813|SAF-T Tube|1500|
260814|SAF-T Clever Dynamite|500|
260815|EZ-Thro Shell|2000|
260816|EZ-Thro Thorium Grenade|1500|
260817|EZ-Thro Dark Bomb|1250|
260818|EZ-Thro Mana Bomb|4000|
260819|EZ-Thro Field Transporter: Gadgetzan|5000|
260820|SAF-T Emergency Ripper: Everlook|5000|
260821|EZ and SAF Field Transporter: Mt. Hyjal|5000|
260822|Ultrasafe Rechargeable Battery|2500|
260823|Dimensional Transporter - Mt. Hyjal|5000|
260824|Gnomish Poultryizer|5000|
260825|Ultralight Goblin Glider|0|
260826|Gnomish Weather Machine NYI|5000|
260827|Stealthman 52|5000|
263509|Skywall Souffle|100|
263511|Recipe: Skywall Souffle|50|
263512|Pincer Bites|100|
263513|Recipe: Pincer Bites|50|
264201|Schematic: SAF-T Tabs|125|
264202|Schematic: SAF-T Dynamite|125|
264203|Schematic: SAF-T Copper Bomb|275|
264204|Schematic: EZ-Thro Wrap|500|
264205|Schematic: EZ-Thro Copper Bomb XL|650|
264206|Schematic: No Slip SAF-T Padding|725|
264207|Schematic: SAF-T Bronze Bomb|375|
264208|Schematic: SAF-T Jumbo Dynamite|450|
264209|Schematic: SAF-T Bell|875|
264210|Schematic: Shafety Sheep|500|
264211|Schematic: EZ-Thro Fireproof Fuse|950|
264212|Schematic: EZ-Thro Bronze Mortar|600|
264213|Schematic: EZ-Thro Grenade|675|
264214|Schematic: SAF-T Casing|800|
264215|Schematic: SAF-T Bomb|800|
264216|Schematic: Emergency Field Cloak|1125|
264217|Schematic: Compact Critter Carrier|1125|
264218|Schematic: EZ-Thro Tru-Trigger|950|
264219|Schematic: Tru-Trigger Frag Bomb|950|
264220|Schematic: SAF-T Disposable Parachute|1250|
264221|Schematic: Gnomish Army Knife|1250|
264222|Schematic: Loot-A-Rang|1375|
264223|Schematic: SAF-T Tube|4000|
264224|Schematic: SAF-T Clever Dynamite|4000|
264225|Schematic: EZ-Thro Shell|5000|
264226|Schematic: EZ-Thro Thorium Grenade|5000|
264227|Schematic: EZ-Thro Dark Bomb|6000|
264228|Schematic: EZ-Thro Mana Bomb|6000|
264229|Schematic: EZ-Thro Field Transporter: Gadgetzan|6000|
264230|Schematic: SAF-T Emergency Ripper: Everlook|6000|
264231|Schematic: EZ and SAF Field Transporter: Mt. Hyjal|6000|
264232|Schematic: Ultrasafe Rechargeable Battery|1500|
264233|Schematic: Dimensional Transporter: Mt. Hyjal|25000|
264234|Schematic: Gnomish Poultryizer|1500|
264235|Schematic: Ultralight Goblin Glider|1500|
264236|Schematic: Gnomish Weather Machine|1500|
264237|Schematic: Stealthman 52|1500|
267341|Sweetpaw Jam|200|
269900|Centaur Banner Deployment Device|500|
269901|Schematic: Centaur Banner Deployment Device|600|
269902|Hoof-Shaped Foot Pedal|100|
269903|Schematic: Hoof-Shaped Foot Pedal|600|
272941|Thick Logs|50000|200000
273085|Blueprint: Fermenter|375|
273086|Blueprint: Anvil|375|
273087|Blueprint: Journeyman Campfire|375|
273092|Blueprint: Repair Bot|375|
273096|Blueprint: Tanning Rack|375|
273099|Blueprint: Spinning Wheel|375|
273101|Blueprint: Expert Campfire|30000|
273102|Blueprint: Cookie's Feast|375|
273103|Blueprint: Arcane Salvager|375|
273105|Blueprint: Toxin Study|375|
273112|Blueprint: Alchemy Laboratory|120000|
273113|Blueprint: Master Forge|120000|
273115|Blueprint: Iron Oven|120000|
273116|Blueprint: Arcane Forge|120000|
273117|Blueprint: Anarchist's Workbench|120000|
273118|Blueprint: Plague Doctor's Laboratory|120000|
273121|Blueprint: Sewing Machine|120000|
273124|Blueprint: Loom|120000|
273125|Lich's Index Finger|5000|
273127|Golem Heart|5000|
273128|Maker's Spark|5000|
273129|Essence of Anarchy|5000|
273130|Undeath Engine|5000|
273131|Bottled Screams|5000|
273952|Pattern: Grovekeeper Trousers|0|
273953|Pattern: Grovekeeper Grips|0|
273954|Pattern: Grovekeeper Shoulderpads|0|
273955|Pattern: Grovekeeper Stompers|0|
273956|Pattern: Grovekeeper Kilt|0|
273957|Pattern: Grovekeeper Mitts|0|
273958|Pattern: Grovekeeper Mantle|0|
273959|Pattern: Grovekeeper Sandals|0|
273960|Pattern: Grovekeeper Legguards|0|
273961|Pattern: Grovekeeper Handguards|0|
273962|Pattern: Grovekeeper Pauldrons|0|
273963|Pattern: Grovekeeper Boots|0|
273964|Pattern: Grovekeeper Leggings|0|
273965|Pattern: Grovekeeper Gauntlets|0|
273966|Pattern: Grovekeeper Spaulders|0|
273967|Pattern: Grovekeeper Treads|0|
273968|Pattern: Wildstalker's Legguards|0|
273969|Pattern: Wildstalker's Gauntlets|0|
273970|Pattern: Wildstalker's Spaulders|0|
273971|Pattern: Wildstalker's Greaves|0|
273972|Pattern: Manaflare Pants|0|
273973|Pattern: Manaflare Gloves|0|
273974|Pattern: Manaflare Mantle|0|
273975|Pattern: Manaflare Boots|0|
273976|Plans: Justice Leggings|0|
273977|Plans: Justice Gauntlets|0|
273978|Plans: Justice Spaulders|0|
273979|Plans: Justice Greaves|0|
273980|Plans: Justice Legplates|0|
273981|Plans: Justice Gloves|0|
273982|Plans: Justice Epaulets|0|
273983|Plans: Justice Treads|0|
273984|Plans: Justice Legguards|0|
273985|Plans: Justice Handguards|0|
273986|Plans: Justice Pauldrons|0|
273987|Plans: Justice Sabatons|0|
273988|Pattern: Pants of Conviction|0|
273989|Pattern: Gloves of Conviction|0|
273990|Pattern: Mantle of Conviction|0|
273991|Pattern: Treads of Conviction|0|
273992|Pattern: Leggings of Conviction|0|
273993|Pattern: Handguards of Conviction|0|
273994|Pattern: Pauldrons of Conviction|0|
273995|Pattern: Boots of Conviction|0|
273996|Pattern: Grimstitch Pants|0|
273997|Pattern: Grimstitch Gloves|0|
273998|Pattern: Grimstitch Spaulders|0|
273999|Pattern: Grimstitch Boots|0|
274000|Pattern: Spiritcaller Leggings|0|
274001|Pattern: Spiritcaller Grips|0|
274002|Pattern: Spiritcaller Spaulders|0|
274003|Pattern: Spiritcaller Treads|0|
274004|Pattern: Spiritcaller Pants|0|
274005|Pattern: Spiritcaller Gauntlets|0|
274006|Pattern: Spiritcaller Epaulets|0|
274007|Pattern: Spiritcaller Greaves|0|
274008|Pattern: Demonheart Leggings|0|
274009|Pattern: Demonheart Gloves|0|
274010|Pattern: Demonheart Spaulders|0|
274011|Pattern: Demonheart Boots|0|
274012|Plans: Legplates of Glory|0|
274013|Plans: Gauntlets of Glory|0|
274014|Plans: Shoulders of Glory|0|
274015|Plans: Greaves of Glory|0|
274016|Plans: Legguards of Glory|0|
274017|Plans: Handguards of Glory|0|
274018|Plans: Pauldrons of Glory|0|
274019|Plans: Sabatons of Glory|0|
274030|Malleable Essence of Nature|0|
274273|Flask of Natural Accuracy|5000|
274274|Flask of Natural Aggression|5000|
274275|Flask of Natural Precision|5000|
274276|Flask of Natural Swiftness|5000|
274277|Recipe: Flask of Natural Accuracy|0|
274278|Recipe: Flask of Natural Aggression|0|
274279|Recipe: Flask of Natural Precision|0|
274280|Recipe: Flask of Natural Swiftness|0|
274387|Swiftfeather Arrow|0|
274388|Swiftstrike Shot|0|
274389|Schematic: Swiftfeather Arrow|0|
274390|Schematic: Swiftstrike Shot|0|
274391|Formula: Enchant Off Hand - Superior Intellect|1250|
274392|Formula: Enchant Off Hand - Excellent Spirit|1250|
274393|Formula: Enchant Off Hand - Wisdom|1500|
274394|Formula: Enchant 2H Weapon - Spellblasting|1500|
274395|Formula: Enchant Shield - Excellent Stamina|1250|
274398|Formula: Enchant Gloves - Superior Strength|1500|
274399|Formula: Enchant Cloak - Agility|1500|
274400|Formula: Enchant Shield - Critical Strike|1250|
274401|Formula: Enchant Bracer - Greater Spellpower|1500|
274415|Recipe: Sweetpaw Jam|1000|
274424|Formula: Enchant Gloves - Lotus Claw|1250|
274490|Centaur Hoofwarmers|7110|
274491|Pattern: Centaur Hoofwarmers|1250|
274971|Briny Seafood Stew|12|
274972|Recipe: Briny Seafood Stew|500|
274976|Plain Ol' Paletusk|75|
274977|Recipe: Plain Ol' Paletusk|500|
275580|Pattern: Venomspew Gloves|18750|
275581|Pattern: Venomspew Cord|18750|
275582|Pattern: Venomspew Footpads|18750|
275583|Pattern: Swarmtender's Gloves|18750|
275584|Pattern: Swarmtender's Cord|18750|
275585|Pattern: Swarmtender's Footpads|18750|
275586|Pattern: Bileblister Claws|18750|
275587|Pattern: Bileblister Girdle|18750|
275588|Pattern: Bileblister Boots|18750|
275589|Pattern: Hivethrasher's Claws|18750|
275590|Pattern: Hivethrasher's Girdle|18750|
275591|Pattern: Hivethrasher's Boots|18750|
275592|Pattern: Scalegut Clenchers|18750|
275593|Pattern: Scalegut Belt|18750|
275594|Pattern: Scalegut Treaders|18750|
275595|Pattern: Broodwatcher's Clenchers|18750|
275596|Pattern: Broodwatcher's Belt|18750|
275597|Pattern: Broodwatcher's Treaders|18750|
275598|Plans: Goregasher Grips|18750|
275599|Plans: Goregasher Support|18750|
275600|Plans: Goregasher Stompers|18750|
275601|Plans: Clutchlord's Grips|18750|
275602|Plans: Clutchlord's Support|18750|
275603|Plans: Clutchlord's Stompers|18750|
275604|Venomspew Gloves|9017|
275605|Venomspew Cord|9050|
275606|Venomspew Footpads|13626|
275607|Swarmtender's Gloves|9117|
275608|Swarmtender's Cord|9149|
275609|Swarmtender's Footpads|13774|
275610|Bileblister Claws|11612|
275611|Bileblister Girdle|11655|
275612|Bileblister Boots|17451|
275613|Hivethrasher's Claws|11738|
275614|Hivethrasher's Girdle|11780|
275615|Hivethrasher's Boots|16390|
275616|Scalegut Clenchers|13126|
275617|Scalegut Belt|13176|
275618|Scalegut Treaders|19928|
275619|Broodwatcher's Clenchers|13275|
275620|Broodwatcher's Belt|13325|
275621|Broodwatcher's Treaders|20152|
275622|Goregasher Grips|15752|
275623|Goregasher Support|15809|
275624|Goregasher Stompers|23622|
275625|Clutchlord's Grips|15927|
275626|Clutchlord's Support|15986|
275627|Clutchlord's Stompers|23882|
276538|Spiritcaller Kilt|40208|
276539|Spiritcaller Gloves|20181|
276540|Spiritcaller Mantle|30523|
276541|Spiritcaller Boots|30639|
276542|Pattern: Spiritcaller Kilt|0|
276543|Pattern: Spiritcaller Gloves|0|
276544|Pattern: Spiritcaller Mantle|0|
276545|Pattern: Spiritcaller Boots|0|
276928|Plans: Cloudy Skyforged Chainmail|312|
276929|Plans: Cloudy Skyforged Wristguards|237|
276930|Plans: Cloudy Skyforged Gauntlets|275|
276931|Plans: Cloudy Skyforged Chain|237|
276932|Plans: Cloudy Skyforged Legguards|312|
276933|Plans: Cloudy Skyforged Greaves|275|
276934|Pattern: Cloudy Gustwoven Harness|312|
276935|Pattern: Cloudy Gustwoven Bracers|237|
276936|Pattern: Cloudy Gustwoven Gloves|275|
276937|Pattern: Cloudy Gustwoven Belt|237|
276938|Pattern: Cloudy Gustwoven Trousers|312|
276939|Pattern: Cloudy Gustwoven Boots|275|
276940|Pattern: Cloudy Windraveled Jerkin|312|
276941|Pattern: Cloudy Windraveled Armguards|237|
276942|Pattern: Cloudy Windraveled Mitts|275|
276943|Pattern: Cloudy Windraveled Strap|237|
276944|Pattern: Cloudy Windraveled Pants|312|
276945|Pattern: Cloudy Windraveled Footwraps|275|
276946|Pattern: Cloudy Stormsewn Vest|312|
276947|Pattern: Cloudy Stormsewn Cuffs|237|
276948|Pattern: Cloudy Stormsewn Handwraps|275|
276949|Pattern: Cloudy Stormsewn Cord|237|
276950|Pattern: Cloudy Stormsewn Leggings|312|
276951|Pattern: Cloudy Stormsewn Shoes|275|
276952|Plans: Azure Skyforged Chainmail|312|
276953|Plans: Azure Skyforged Wristguards|237|
276954|Plans: Azure Skyforged Gauntlets|275|
276955|Plans: Azure Skyforged Chain|237|
276956|Plans: Azure Skyforged Legguards|312|
276957|Plans: Azure Skyforged Greaves|275|
276958|Pattern: Azure Gustwoven Harness|312|
276959|Pattern: Azure Gustwoven Bracers|237|
276960|Pattern: Azure Gustwoven Gloves|275|
276961|Pattern: Azure Gustwoven Belt|237|
276962|Pattern: Azure Gustwoven Trousers|312|
276963|Pattern: Azure Gustwoven Boots|275|
276964|Pattern: Azure Windraveled Jerkin|312|
276965|Pattern: Azure Windraveled Armguards|237|
276966|Pattern: Azure Windraveled Mitts|275|
276967|Pattern: Azure Windraveled Strap|237|
276968|Pattern: Azure Windraveled Pants|312|
276969|Pattern: Azure Windraveled Footwraps|275|
276970|Pattern: Azure Stormsewn Vest|312|
276971|Pattern: Azure Stormsewn Cuffs|237|
276972|Pattern: Azure Stormsewn Handwraps|275|
276973|Pattern: Azure Stormsewn Cord|237|
276974|Pattern: Azure Stormsewn Leggings|312|
276975|Pattern: Azure Stormsewn Shoes|275|
276976|Plans: Cloudy Skyforged Helm|25000|
276977|Plans: Cloudy Skyforged Pauldrons|25000|
276978|Pattern: Cloudy Gustwoven Hood|25000|
276979|Pattern: Cloudy Gustwoven Spaulders|25000|
276980|Pattern: Cloudy Windraveled Cover|25000|
276981|Pattern: Cloudy Windraveled Drapes|25000|
276982|Pattern: Cloudy Stormsewn Cowl|25000|
276983|Pattern: Cloudy Stormsewn Epaulets|25000|
276984|Plans: Azure Skyforged Helm|25000|
276985|Plans: Azure Skyforged Pauldrons|25000|
276986|Pattern: Azure Gustwoven Hood|25000|
276987|Pattern: Azure Gustwoven Spaulders|25000|
276988|Pattern: Azure Windraveled Cover|25000|
276989|Pattern: Azure Windraveled Drapes|25000|
276990|Pattern: Azure Stormsewn Cowl|25000|
276991|Pattern: Azure Stormsewn Epaulets|25000|
276992|Cloudy Skyforged Chainmail|0|
276993|Cloudy Skyforged Wristguards|0|
276994|Cloudy Skyforged Gauntlets|0|
276995|Cloudy Skyforged Chain|0|
276996|Cloudy Skyforged Legguards|0|
276997|Cloudy Skyforged Greaves|0|
276998|Cloudy Gustwoven Harness|0|
276999|Cloudy Gustwoven Bracers|0|
277000|Cloudy Gustwoven Gloves|0|
277001|Cloudy Gustwoven Belt|0|
277002|Cloudy Gustwoven Trousers|0|
277003|Cloudy Gustwoven Boots|0|
277004|Cloudy Windraveled Jerkin|0|
277005|Cloudy Windraveled Armguards|0|
277006|Cloudy Windraveled Mitts|0|
277007|Cloudy Windraveled Strap|0|
277008|Cloudy Windraveled Pants|0|
277009|Cloudy Windraveled Footwraps|0|
277010|Cloudy Stormsewn Vest|0|
277011|Cloudy Stormsewn Cuffs|0|
277012|Cloudy Stormsewn Handwraps|0|
277013|Cloudy Stormsewn Cord|0|
277014|Cloudy Stormsewn Leggings|0|
277015|Cloudy Stormsewn Shoes|0|
277016|Azure Skyforged Chainmail|0|
277017|Azure Skyforged Wristguards|0|
277018|Azure Skyforged Gauntlets|0|
277019|Azure Skyforged Chain|0|
277020|Azure Skyforged Legguards|0|
277021|Azure Skyforged Greaves|0|
277022|Azure Gustwoven Harness|0|
277023|Azure Gustwoven Bracers|0|
277024|Azure Gustwoven Gloves|0|
277025|Azure Gustwoven Belt|0|
277026|Azure Gustwoven Trousers|0|
277027|Azure Gustwoven Boots|0|
277028|Azure Windraveled Jerkin|0|
277029|Azure Windraveled Armguards|0|
277030|Azure Windraveled Mitts|0|
277031|Azure Windraveled Strap|0|
277032|Azure Windraveled Pants|0|
277033|Azure Windraveled Footwraps|0|
277034|Azure Stormsewn Vest|0|
277035|Azure Stormsewn Cuffs|0|
277036|Azure Stormsewn Handwraps|0|
277037|Azure Stormsewn Cord|0|
277038|Azure Stormsewn Leggings|0|
277039|Azure Stormsewn Shoes|0|
277040|Cloudy Skyforged Helm|0|
277041|Cloudy Skyforged Pauldrons|0|
277042|Cloudy Gustwoven Hood|0|
277043|Cloudy Gustwoven Spaulders|0|
277044|Cloudy Windraveled Cover|0|
277045|Cloudy Windraveled Drapes|0|
277046|Cloudy Stormsewn Cowl|0|
277047|Cloudy Stormsewn Epaulets|0|
277048|Azure Skyforged Helm|0|
277049|Azure Skyforged Pauldrons|0|
277050|Azure Gustwoven Hood|0|
277051|Azure Gustwoven Spaulders|0|
277052|Azure Windraveled Cover|0|
277053|Azure Windraveled Drapes|0|
277054|Azure Stormsewn Cowl|0|
277055|Azure Stormsewn Epaulets|0|
277132|Harvester Override Signalcaster|200|
277470|Schematic: Harvester Override Signalcaster|300|
277672|Rough Copper Chain Boots|49|
277673|Plans: Rough Copper Chain Boots|150|
277715|Light Leather Reagent Bag|100|
277716|Pattern: Light Leather Reagent Bag|30|
279246|Torch of Light|13687|
279247|Steadfast Libram|18929|
279248|Libram of Infusion|18929|
279249|Totem of Urgency|18929|
279250|Idol of Swiftness|18929|
279251|Idol of the Ursine Twins|18929|
279252|Elderwild Waistcord|15518|
279253|Outlaw's Collar|21404|
279254|Elderwild Pants|5252|
279255|Eternity Pauldrons|22503|
279256|Tranquil Wristguards|840|
279257|Mourning Handguards|17210|
279258|Wild Leather Armor Kit|5000|
279259|Ironwood Blade|10484|
279260|Forest Defender's Axe|5062|
279261|Greenhammer|53222|
279262|Evergreen Shield|19893|
279263|Depleted Thorium Sabatons|13732|
279264|Heavy Thorium Gauntlets|13149|
279265|Azerothium Legplates|13732|
279266|Robes of Fiery Devastation|21117|
279267|Mana-infused Cord|3262|
279268|Rime-encrusted Boots|17158|
279269|Fel Cape|9999|
279270|Cloak of Earth and Sky|9999|
279271|Felblood Soul Bag|80000|
279272|SAF-T Ultra Precision Scope|25000|
279273|Hyper Deluxe Sniper Rifle Mk XVII|66347|
279295|Formula: Torch of Light|125000|
279296|Formula: Steadfast Libram|125000|
279297|Formula: Libram of Infusion|125000|
279298|Formula: Totem of Urgency|125000|
279299|Formula: Idol of Swiftness|125000|
279300|Formula: Idol of the Ursine Twins|125000|
279301|Pattern: Elderwild Waistcord|125000|
279302|Pattern: Outlaw's Collar|125000|
279303|Pattern: Elderwild Pants|125000|
279304|Pattern: Eternity Pauldrons|125000|
279305|Pattern: Tranquil Wristguards|125000|
279306|Pattern: Mourning Handguards|125000|
279307|Pattern: Wild Leather Armor Kit|125000|
279308|Plans: Ironwood Blade|125000|
279309|Plans: Forest Defender's Axe|125000|
279310|Plans: Greenhammer|125000|
279311|Plans: Evergreen Shield|125000|
279312|Plans: Depleted Thorium Sabatons|125000|
279313|Plans: Heavy Thorium Gauntlets|125000|
279314|Plans: Azerothium Legplates|125000|
279315|Pattern: Robes of Fiery Devastation|125000|
279316|Pattern: Mana-infused Cord|125000|
279317|Pattern: Rime-encrusted Boots|125000|
279318|Pattern: Fel Cape|125000|
279319|Pattern: Cloak of Earth and Sky|125000|
279320|Pattern: Felblood Soul Bag|125000|
279321|Schematic: SAF-T Ultra Precision Scope|125000|
279322|Schematic: Hyper Deluxe Sniper Rifle Mk XVII|125000|
279940|Toxin Study|0|
279941|Tanning Rack|0|
279943|Spinning Wheel|0|
279944|Sharpening Wheel|0|
279945|Sewing Machine|0|
279948|Rock Garden|0|
279949|Repair Bot|0|
279950|Reagent Bot|0|
279951|Plague Doctor's Laboratory|0|
279952|Molten Foundry|0|
279955|Master Forge|0|
279956|Mana Well|0|
279957|Cookie's Feast|0|
279959|Loom|0|
279960|Lodestone|0|
279961|Journeyman Campfire Kit|0|
279968|First Aid Kit|0|
279970|Fermenter|0|
279972|Faction Banner|0|
279973|Faction Banner|0|
279974|Expert Campfire Kit|0|
279976|Enchanted Lute|0|
279978|Camp Tent|0|
279981|Basic Campfire Kit|0|
279982|Iron Oven|0|
279985|Arcane Salvager|0|
279987|Arcane Forge|0|
279988|Anvil|0|
279989|Anarchist's Workbench|0|
279990|Alchemy Laboratory|0|
280306|Whimsical Waistwrap|1710|
280307|Gizmo Girdle|1716|
280308|Clanking Cord|1033|
280310|Floppy Goggles|4987|
280311|Bent Goggles|3764|
280312|Stuckbutton Goggles|3784|
280313|Dented Goggles|2201|
280321|Schematic: Whimsical Waistwrap|875|
280322|Schematic: Gizmo Girdle|875|
280323|Schematic: Clanking Cord|875|
280324|Schematic: Serrated Strap|1250|
280325|Schematic: Floppy Goggles|1000|
280326|Schematic: Bent Goggles|1000|
280327|Schematic: Stuckbutton Goggles|1000|
280328|Schematic: Dented Goggles|1000|
284869|Unsanctified Grenade|1500|
284870|Schematic: Unsanctified Grenade|3000|
284871|Recipe: Transmute Legionite|12500|
285275|Satchel of Copper Bombs|821|
285276|Satchel of Bronze Bombs|4484|
285277|Satchel of Iron Bombs|13124|
285278|Satchel of Dark Iron Bombs|26602|
285279|Cracked Blacksmith Hammer|1411|
285280|Mithril Blacksmith Hammer|7658|
285281|Arcanite Blacksmith Hammer|26186|
285285|Schematic: Satchel of Copper Bombs|1000|
285286|Schematic: Satchel of Bronze Bombs|1000|
285287|Schematic: Satchel of Iron Bombs|1000|
285288|Schematic: Satchel of Dark Iron Bombs|1000|
285289|Plans: Cracked Blacksmith Hammer|1000|
285290|Plans: Mithril Blacksmith Hammer|1000|
285291|Plans: Arcanite Blacksmith Hammer|1000|
286076|Schematic: Small Purple Rocket|175|
286077|Schematic: Small White Rocket|175|
286078|Schematic: Small Yellow Rocket|175|
286079|Schematic: Large Purple Rocket|275|
286080|Schematic: Large White Rocket|275|
286081|Schematic: Large Yellow Rocket|275|
286082|Schematic: Purple Rocket Cluster|175|
286083|Schematic: White Rocket Cluster|175|
286084|Schematic: Yellow Rocket Cluster|175|
286085|Schematic: Large Purple Rocket Cluster|275|
286086|Schematic: Large White Rocket Cluster|275|
286087|Schematic: Large Yellow Rocket Cluster|275|
286152|Plated Armorfish|8|
286153|Recipe: Plated Armorfish|0|
289560|Formula: Enchant Boots - Speed|1550|
]==]
