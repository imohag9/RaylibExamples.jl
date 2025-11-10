@enum GameScreen LOGO TITLE OPTIONS GAMEPLAY ENDING
@enum KoalaState JUMPING KICK FINALFORM GRABBED ONWIND
@enum SeasonState WINTER SPRING SUMMER FALL TRANSITION

# --- Forward-declare Entity Structs ---
# This helps with type-hinting inside the Game struct
abstract type AbstractEnemy end
abstract type AbstractHazard end
abstract type AbstractCollectible end
abstract type AbstractParticleSystem end

# --- The Main Game State Struct ---

mutable struct Game
    # Screen and State
    screenWidth::Int
    screenHeight::Int
    currentScreen::GameScreen
    finishScreen::Int
    killer::Int # 0:Fire, 1:Snake, 2:Dingo, 3:Owl, 4:Natural, 5:Bee, 6:Eagle

    # Transition Logic
    onTransition::Bool
    transAlpha::Float32
    transFadeOut::Bool
    transToScreen::GameScreen

    # Assets
    font::RaylibWrapper.Font
    colorBlend::Shader
    atlas01::Texture2D
    atlas02::Texture2D
    music::Music
    fxJump::Sound
    fxDash::Sound
    fxEatLeaves::Sound
    fxHitResin::Sound
    fxWind::Sound
    fxDieSnake::Sound
    fxDieDingo::Sound
    fxDieOwl::Sound

    # Gameplay State
    playerBounds::Rectangle
    koalaState::KoalaState
    bamboo::Vector{Rectangle}
    bambooActive::Vector{Bool}
    
    # Physics and Timers
    gravity::Float32
    velocity::Float32
    jumpSpeed::Float32
    speedMod::Float32
    scrollSpeed::Float32
    bambooTimer::Int
    bambooSpawnTime::Int
    globalFrameCounter::Int
    
    # Koala Animation
    koalaFrame::Int
    koalaFrameCounter::Int
    
    # Transformation
    transforming::Bool
    transformTimer::Int
    power::Int # Power bar for final form
    
    # Season & Time State
    seasonState::SeasonState
    initSeason::SeasonState
    seasonTimer::Int
    monthTimer::Int
    currentMonth::Int
    seasons::Int # Count of seasons survived
    years::Int
    initYears::Int
    rainChance::Int
    
    # Color Palette & Transition
    color00::Color; color01::Color; color02::Color; color03::Color
    initColor00::Color; finalColor00::Color
    initColor01::Color; finalColor01::Color
    initColor02::Color; finalColor02::Color
    initColor03::Color; finalColor03::Color
    transitionFramesCounter::Int

    # Collectibles
    leaves::Vector{Any} # Vector{Leaf}
    currentLeaves::Int
    initLeaves::Int

    # Enemies
    snakes::Vector{Any} # Vector{Snake}
    dingos::Vector{Any} # Vector{Dingo}
    owls::Vector{Any}   # Vector{Owl}
    enemyAnimCounter::Int
    killHistory::Vector{Int}
    killCounter::Int
    progressionSpawnChance::Int # <-- MODIFIED: Added this field

    # Hazards
    fires::Vector{Any}  # Vector{Fire}
    ices::Vector{Any}   # Vector{Ice}
    resins::Vector{Any} # Vector{Resin}
    winds::Vector{Any}  # Vector{Wind}
    onResin::Bool
    resinBreakTaps::Int
    windTimer::Int
    fireAnimCounter::Int
    score::Int

    # Particle Systems
    snowParticleSystem::Any # ParticleSystem
    # ... add other particle systems here ...

    # Constructor to initialize default values
    function Game()
        game = new()
        game.screenWidth = 1280
        game.screenHeight = 720
        game.currentScreen = LOGO
        game.finishScreen = 0
        game.onTransition = false
        game.transAlpha = 0.0
        game.transFadeOut = false
        game.transToScreen = LOGO
        
        # Initialize vectors to be filled later
        game.killHistory = zeros(Int, 128)
        game.progressionSpawnChance = 0 # <-- MODIFIED: Initialized the new field

        return game
    end
end