const MAX_BAMBOO = 16
const MAX_ENEMIES = 16
const MAX_LEAVES = 14
const MAX_FIRES = 10
const MAX_ICES = 10
const MAX_RESINS = 10
const MAX_WINDS = 10

const SPEED = 3.0
const JUMP = 15.0
const FLYINGMOV = 10.0
const GRAVITY = 1.0
const ICEGRAVITY = 4.0
const KICKSPEED = 3.0

const SEASONCHANGE = 1200
const SEASONTRANSITION = SEASONCHANGE ÷ 6

const MINTIMESPAWN = 35
const MAXTIMESPAWN = 85

const SNAKESCORE = 100
const DINGOSCORE = 100
const OWLSCORE = 100

function init_gameplay_screen!(game::Game)
    # Player
    game.playerBounds = Rectangle(game.screenWidth * 0.26, 100, 35, 60)
    game.koalaState = GRABBED
    
    # Physics & Timers
    game.gravity = GRAVITY
    game.velocity = 0.0
    game.jumpSpeed = 6.0
    game.speedMod = 1.2
    game.scrollSpeed = 1.6
    game.globalFrameCounter = 0
    
    # Trees
    game.bamboo = [Rectangle(0,0,50,game.screenHeight) for _ in 1:MAX_BAMBOO]
    game.bambooActive = [false for _ in 1:MAX_BAMBOO]
    for i in 1:6
        game.bamboo[i] = Rectangle(150 + 200*(i-1), 0, 50, game.screenHeight)
        game.bambooActive[i] = true
    end
    game.bambooTimer = 0
    game.bambooSpawnTime = rand(MINTIMESPAWN:MAXTIMESPAWN)
    
    # Animation
    game.koalaFrame = 0
    game.koalaFrameCounter = 0
    game.enemyAnimCounter = 0
    game.fireAnimCounter = 0

    # Transformation
    game.transforming = false
    game.transformTimer = 0
    game.power = 360 # Full power bar
    
    # Season & Time
    game.seasonTimer = 0
    game.monthTimer = 0
    game.years = 2025
    game.initYears = 2025
    game.seasons = 0
    game.transitionFramesCounter = 0
    
    start_season = SeasonState(rand(0:3))
    game.initSeason = start_season
    if start_season == SUMMER
        game.currentMonth = 11; game.color00 = Color(129, 172, 86, 255); game.color01 = Color(145, 165, 125, 255); game.color02 = Color(161, 130, 73, 255); game.color03 = Color(198, 103, 51, 255)
    elseif start_season == FALL
        game.currentMonth = 2; game.color00 = Color(242, 113, 62, 255); game.color01 = Color(190, 135, 114, 255); game.color02 = Color(144, 130, 101, 255); game.color03 = Color(214, 133, 58, 255)
    elseif start_season == WINTER
        game.currentMonth = 5; game.color00 = Color(130, 130, 181, 255); game.color01 = Color(145, 145, 166, 255); game.color02 = Color(104, 142, 144, 255); game.color03 = Color(57, 140, 173, 255)
    else # SPRING
        game.currentMonth = 8; game.color00 = Color(196, 176, 49, 255); game.color01 = Color(178, 163, 67, 255); game.color02 = Color(133, 143, 90, 255); game.color03 = Color(133, 156, 42, 255)
    end
    game.seasonState = start_season

    # Collectibles
    game.leaves = [Leaf(Rectangle(0,0,30,30), false, LIL_A, false) for _ in 1:MAX_LEAVES]
    game.currentLeaves = 0
    game.initLeaves = 0
    
    # Entities
    game.snakes = [Snake(Rectangle(-500,0,50,60), false, false, 0.0) for _ in 1:MAX_ENEMIES]
    game.dingos = [Dingo(Rectangle(-500,0,64,90), false, false, 0.0) for _ in 1:MAX_ENEMIES]
    game.owls = [Owl(Rectangle(-500,0,40,60), Vector2(0,0), false, false, 0.0) for _ in 1:MAX_ENEMIES]
    game.fires = [Fire(Rectangle(-200, game.screenHeight-30, 30, 720), false, false) for _ in 1:MAX_FIRES]
    game.ices = [Ice(Rectangle(-100,0,10,game.screenHeight), false) for _ in 1:MAX_ICES]
    game.resins = [Resin(Rectangle(-100,0,32,50), false) for _ in 1:MAX_RESINS]
    game.winds = [Wind(Rectangle(-100,0,70,100), false) for _ in 1:MAX_WINDS]
    
    game.onResin = false
    game.resinBreakTaps = 0
    game.windTimer = 0
    game.killCounter = 0
    game.finishScreen = 0
    game.score = 0
    
    # Particle Systems
    game.snowParticleSystem = ParticleSystem(128)

    return nothing
end

function update_gameplay_screen!(game::Game)
    if game.finishScreen != 0 return end

    game.globalFrameCounter += 1
    
    # --- Transformation Logic ---
    if game.transforming
        game.transformTimer += 1
        game.speedMod = 0 # Freeze the world
        
        if game.transformTimer >= 120
            game.transforming = false
            game.speedMod = 5.0 # High-speed flight
            game.power = 360 # Full power bar
        end
        return
    end

    # --- Season & Time Update ---
    game.seasonTimer += 1
    game.monthTimer += 1
    
    monthChange = SEASONCHANGE ÷ 3
    if game.monthTimer >= monthChange
        game.monthTimer = 0
        game.currentMonth = (game.currentMonth + 1) % 12
        if game.currentMonth == 0 
            game.years += 1 
            game.seasons += 4
        end
    end

    next_season = game.seasonState
    if game.currentMonth in [11, 0, 1]; next_season = SUMMER
    elseif game.currentMonth in [2, 3, 4]; next_season = FALL
    elseif game.currentMonth in [5, 6, 7]; next_season = WINTER
    elseif game.currentMonth in [8, 9, 10]; next_season = SPRING
    end
    
    if next_season != game.seasonState
        game.seasonState = next_season
        game.transitionFramesCounter = 0
        # Store initial colors for transition
        game.initColor00 = game.color00; game.initColor01 = game.color01; game.initColor02 = game.color02; game.initColor03 = game.color03
        # Define final (target) colors
        if next_season == FALL; game.finalColor00 = Color(242,113,62,255); #... and so on
        elseif next_season == WINTER; game.finalColor00 = Color(130,130,181,255); #... and so on
        elseif next_season == SPRING; game.finalColor00 = Color(196,176,49,255); #... and so on
        else; game.finalColor00 = Color(129,172,86,255); #... and so on
        end
        
        # <-- MODIFIED: Increase spawn chance every 2 seasons, with a max cap of 40%
        game.progressionSpawnChance = min(game.seasons ÷ 2, 40)
    end

    if game.transitionFramesCounter < SEASONTRANSITION
        game.transitionFramesCounter += 1
        game.color00 = color_transition(game.initColor00, game.finalColor00, game.transitionFramesCounter, SEASONTRANSITION)
        # ... and so on for color01, 02, 03
    end

    # --- Tree Spawning & Scrolling ---
    speed = SPEED * game.speedMod
    game.bambooTimer += 1
    if game.bambooTimer > game.bambooSpawnTime
        occupied_slots = Int[]
        
        # We need to create a function that calls all spawn functions
        # For now, just spawn the tree
        spawn_bamboo!(game, occupied_slots)
        
        game.bambooTimer = 0
        game.bambooSpawnTime = rand(MINTIMESPAWN:MAXTIMESPAWN)
    end

    for i in 1:MAX_BAMBOO
        if game.bambooActive[i]
            game.bamboo[i].x -= speed
            if game.bamboo[i].x < -game.bamboo[i].width
                game.bambooActive[i] = false
            end
        end
    end

    # --- Player State Machine & Update ---
    if game.koalaState == GRABBED
        onIce = any(ice -> ice.active && CheckCollisionRecs(game.playerBounds, ice.rect), game.ices)
        game.gravity = onIce ? ICEGRAVITY : GRAVITY

        if IsKeyDown(KEY_DOWN) game.playerBounds.y += KICKSPEED end
        game.playerBounds.y += game.gravity

        if IsKeyPressed(KEY_SPACE)
            game.koalaState = JUMPING
            game.velocity = JUMP
            PlaySound(game.fxJump)
        elseif IsKeyPressed(KEY_DOWN)
            game.koalaState = KICK
            game.gravity = KICKSPEED
            PlaySound(game.fxDash)
        end
    
    elseif game.koalaState == JUMPING || game.koalaState == KICK
        if game.koalaState == JUMPING
            game.playerBounds.x += game.jumpSpeed
            game.velocity -= 1.0
        else # KICK
            game.gravity += 1.0
            game.playerBounds.x -= speed
        end
        game.playerBounds.y -= game.velocity

        for i in 1:MAX_BAMBOO
            if game.bambooActive[i] && CheckCollisionRecs(game.playerBounds, game.bamboo[i])
                game.koalaState = GRABBED
                game.playerBounds.x = game.bamboo[i].x - 25
                break
            end
        end

    elseif game.koalaState == FINALFORM
        # ... (Final form logic)
    end

    # Death condition
    if game.playerBounds.y > game.screenHeight || game.playerBounds.x < -game.playerBounds.width
        game.finishScreen = 1
        game.killer = 4 # Natural death
    end

    # --- Update Enemies, Hazards, Collectibles ---
    update_enemies!(game) # This function will contain all enemy logic

    # --- Update Animations ---
    game.koalaFrameCounter += 1
    if game.koalaFrameCounter >= 24
        game.koalaFrame = (game.koalaFrame + 1) % 3
        game.koalaFrameCounter = 0
    end
end

function draw_gameplay_screen(game::Game)
    BeginShaderMode(game.colorBlend)
        DrawTexturePro(game.atlas02, gameplay_background, Rectangle(0,0,1280,720), Vector2(0,0), 0, game.color02)
        # We would draw parallax layers here
    EndShaderMode()

    # Draw Trees (Bamboo)
    for i in 1:MAX_BAMBOO
        if game.bambooActive[i]
            DrawTexturePro(game.atlas02, gameplay_props_tree, game.bamboo[i],Vector2(0,0), 0, game.color03)
        end
    end

    # Draw Enemies
    draw_enemies(game)

    # Draw Koala
    if game.finishScreen == 0 # If alive
        if game.koalaState == GRABBED
            sprite = Rectangle(gameplay_koala_idle.x + (gameplay_koala_idle.width/3) * game.koalaFrame, gameplay_koala_idle.y, gameplay_koala_idle.width/3, gameplay_koala_idle.height)
            DrawTextureRec(game.atlas01, sprite, Vector2(game.playerBounds.x - 35, game.playerBounds.y - 40), WHITE)
        elseif game.koalaState == JUMPING
            DrawTextureRec(game.atlas01, gameplay_koala_jump, Vector2(game.playerBounds.x - 35, game.playerBounds.y - 40), WHITE)
        elseif game.koalaState == KICK
            DrawTextureRec(game.atlas01, gameplay_koala_dash, Vector2(game.playerBounds.x - 35, game.playerBounds.y - 40), WHITE)
        end
    else # Dead
        DrawTextureRec(game.atlas01, gameplay_koala_die, Vector2(game.playerBounds.x - 35, game.playerBounds.y - 40), WHITE)
    end

    # Draw UI
    DrawTextEx(game.font, "Score: $(game.score)", Vector2(10, 10), game.font.baseSize, 1, BLACK)
    DrawTextEx(game.font, "Leaves: $(game.currentLeaves)", Vector2(10, 40), game.font.baseSize, 1, BLACK)
end

function finish_gameplay_screen(game::Game)
    return game.finishScreen
end

# --- Helper function for spawning all entities on a new tree ---
function spawn_bamboo!(game::Game, occupied_slots::Vector{Int})
    for i in 1:MAX_BAMBOO
        if !game.bambooActive[i]
            tree_x = Cfloat(game.screenWidth)
            game.bamboo[i] = Rectangle(tree_x, 0, 50, game.screenHeight)
            game.bambooActive[i] = true
            
            # Spawn logic
            spawn_snake!(game, tree_x, occupied_slots)
            spawn_dingo!(game, tree_x, occupied_slots)
            spawn_owl!(game, tree_x, occupied_slots)
            spawn_fire!(game, tree_x)
            spawn_ice!(game, tree_x)
            spawn_resin!(game, tree_x, occupied_slots)
            spawn_wind!(game, tree_x, occupied_slots)
            spawn_leaf!(game, tree_x, occupied_slots)

            return
        end
    end
end