-- --------------------------
-- AI DEDICATED TO "AI_PET"
-- --------------------------
-- AI_PET Mod is a sample of what can be done.
-- The base idea will be that the summoned pet is
-- not aggressive toward owner. Whenever it has nothing to
-- do, it will attempt to follow its master.
-- Othervise, it will try to attack the master s target.

-- -----------------------
-- Unfinished stuffs:-
-- * Monster dies when master logout.
-- * Monster teleport when master is in another map.
-- * Monster walk in safe zone.
-- -----------------------

-- **************************************
-- This script was edited by YellowFlash.
-- The pet will teleport to the master when he's away.
-- The pet will attack other monster's near.
-- The pet can buff the master.
-- You cannot release it anywhere.
-- This credits stays here.
-- **************************************


print( "        * Loading AI_PET functions" )



-- This is what happen when a pet has a target
function AI_PET_has_target(monster, target)
	-- If target is friendly, change target. Othervise, attack it !
	local master = GetChaHost(monster)
	local skill_id = select_skill(monster)
	-- If target is friendly, change target. Othervise, attack it !
	if (isFriendly(monster, target) == true) then
		clear_target(monster)
	else
		ChaUseSkill(monster, target, skill_id)
	end
	local distance_to_master = get_distance(monster, master)
	if distance_to_master > 800 then
	local hx, hy = GetChaPos(master)
	local rx = 200 - Rand(400)
	local ry = 200 - Rand(400)
	flee(monster,target)
	clear_target(monster)
	ChaMove(monster, hx + rx, hy + ry)
	end
end


-- This is what happen when a pet has no target
-- Define the phrases table outside the function for better performance
local pet_phrases = {
    "Stop staring at us!!",
    "I'm following my master {master_name}.",
    "We are a great combo!",
    "As chinchilas nao tomam banho em agua; lavam-se em po de vulcao.",
    "As vacas tem sotaques regionais no mugido, dependendo da regiao onde cresceram.",
    "Os wombats produzem fezes em forma de cubo para evitar que rolem das rochas.",
    "Os golfinhos drogam-se intencionalmente dando dentadas suaves em peixes-balao.",
    "Os tubaroes apareceram ha 400 milhoes de anos e as arvores ha 350 milhoes.",
    "As pombas conseguem diferenciar a pintura de Monet da de Picasso.",
    "Os flamingos ganham a cor cor-de-rosa por comerem camarao e algas.",
    "Os gatos nao conseguem sentir o sabor doce por falta de recetores gustativos.",
    "O caranguejo-hermitao troca de concha em fila indiana organizada por tamanho.",
    "As nutrias marinhas dao as maos enquanto dormem para nao serem levadas pela corrente.",
    "A Australia travou uma guerra contra emus em 1932... e os emus venceram.",
    "O Rei Luis XIV de Franca so tomou cerca de tres banhos na vida inteira.",
    "Napoleao Bonaparte foi uma vez atacado e forcado a fugir de uma horda de coelhos.",
    "Na decada de 1830, o ketchup era vendido na America como remedio para a diarreia.",
    "Antes dos despertadores, existia a profissao de disparar ervilhas as janelas.",
    "No seculo XIX, as proteses dentarias eram feitas com dentes de soldados mortos.",
    "A guerra mais curta da historia durou apenas 38 minutos entre o Reino Unido e Zanzibar.",
    "A mumia do farao Ramses II recebeu um passaporte egipcio valido para viajar para Franca.",
    "No seculo XVIII, os ananases eram tao caros que as pessoas os alugavam para festas.",
    "Isaac Newton espetou uma agulha de tricot atras do proprio olho para testar a visao.",
    "Ha mais bacterias no teu umbigo do que especies num ecossistema florestal medio.",
    "O corpo humano e bioluminescente, mas a luz emitida e 1000 vezes mais fraca que a visao.",
    "Uma pessoa media produz suor suficiente ao longo da vida para encher duas piscinas.",
    "O queijo Limburger e feito com a mesma bacteria responsável pelo mau cheiro dos pes.",
    "O acido gastrico do teu estomago e forte o suficiente para dissolver laminas.",
    "Passas cerca de 10% do teu tempo acordado de olhos fechados so a piscar.",
    "Tal como os dedos, a tua lingua tem uma impressao unica no mundo.",
    "Em proporcao ao tamanho, o musculo mais forte do corpo humano e a masseter.",
    "A cada 10 anos, o teu esqueleto renova-se completamente por troca celular.",
    "Antes da televisao a cores, a maioria das pessoas relatava sonhar em preto e branco.",
    "Botanicamente, o morango nao e uma baga, mas a banana, a melancia e o tomate sao.",
    "Uma nuvem acumulada tipo cumulo pode pesar cerca de 500 toneladas.",
    "O mel nunca se estraga; foi encontrado mel comestivel em tumulos egipcios.",
    "Se jogares golfe na Lua, a bola viaja quase tres kilometros.",
    "A empresa LEGO e a maior produtora de pneus do mundo em numero de unidades.",
    "E vendida uma embalagem de Nutella a cada 2,5 segundos no planeta.",
    "A Nintendo foi fundada em 1889 como uma empresa de cartas de baralho artesanais.",
    "O Tetris foi o primeiro jogo de computador a ser jogado no espaco exterior.",
    "A cor media do Universo combinada pelos astronomos chama-se Cosmic Latte.",
    "As cenouras originais eram roxas e amarelas; a laranja foi criada por motivos politicos.",
    "Na Ilha da Queimada Grande ha entre 1 a 5 cobras venenosas por metro quadrado.",
    "A maior fronteira terrestre da Franca e com o Brasil atraves da Guiana Francesa.",
    "A area de superficie da Russia e maior do que a area total do planeta anao Plutao.",
    "A Islandia e um dos unicos locais habitados do mundo onde nao existem mosquitos.",
    "A Antartida e tecnicamente o maior continente desertico do mundo.",
    "Em 1814, o rompimento de um tanque de cerveja em Londres inundou as ruas e matou 8 pessoas.",
    "O passaporte canadiano tem imagens secretas que so aparecem sob luz ultravioleta.",
    "O Canada tem mais lagos do que todo o resto do mundo combinado.",
    "A Torre Eiffel pode crescer ate 15 cm no verao devido a dilatacao termica.",
    "O pais insular de Nauru nao tem capital oficial designada."
}

-- Count the table size once when the script loads
local pet_phrases_count = table.getn(pet_phrases)

function AI_PET_no_target(monster)
    local master = GetChaHost(monster)
    
    if (master == nil) then
        SetChaAIType(monster, AI_ATK)
        return
    end
    
    local distance_to_master = get_distance(monster, master)
    
    if distance_to_master > 400 then
        local hx, hy = GetChaPos(master)
        local rx = 200 - Rand(400)
        local ry = 200 - Rand(400)
        ChaMove(monster, hx + rx, hy + ry)
        
    end
    -- Set this modifier to control talk frequency (3 = ~33% chance, 25 = ~4% chance)
    local CHANCE_MODIFIER = 1000 
    local ceiling = pet_phrases_count * CHANCE_MODIFIER 
    local Rad = math.random(1, ceiling)
    
    if pet_phrases[Rad] then
        local phrase = pet_phrases[Rad]
        
        if string.find(phrase, "{master_name}") then
            phrase = string.gsub(phrase, "{master_name}", GetChaDefaultName(master))
        end
        
        Say(monster, phrase)
    end
end

-- This is what happen everytime
function AI_PET_tick(monster)
	local master = GetChaHost(monster)
	local name = GetChaDefaultName(master)
	if(monsterPet[master] == nil)then
		monsterPet[master] = monster
	end
end

