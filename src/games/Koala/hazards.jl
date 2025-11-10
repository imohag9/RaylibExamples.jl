mutable struct Fire <: AbstractHazard
    rect::Rectangle
    active::Bool
    is_climbing::Bool
end

mutable struct Ice <: AbstractHazard
    rect::Rectangle
    active::Bool
end

mutable struct Resin <: AbstractHazard
    rect::Rectangle
    active::Bool
end

mutable struct Wind <: AbstractHazard
    rect::Rectangle
    active::Bool
end

const FIRESPAWNCHANCE = 30
const ICESPAWNCHANCE = 30
const RESINSPAWNCHANCE = 30
const WINDSPAWNCHANCE = 30

function spawn_fire!(game::Game, tree_x::Float32)
    if rand(1:100) > FIRESPAWNCHANCE || game.seasonState != SUMMER return end
    for fire in game.fires
        if !fire.active
            fire.rect.x = tree_x - 5
            fire.rect.y = game.screenHeight - 30
            fire.active = true
            fire.is_climbing = false
            return
        end
    end
end

function spawn_ice!(game::Game, tree_x::Float32)
    if rand(1:100) > ICESPAWNCHANCE || game.seasonState != WINTER return end
    for ice in game.ices
        if !ice.active
            ice.rect.x = tree_x + 5
            ice.rect.y = 0
            ice.active = true
            return
        end
    end
end

function spawn_resin!(game::Game, tree_x::Float32, occupied_slots::Vector{Int})
    if rand(1:100) > RESINSPAWNCHANCE || game.seasonState != SPRING return end
    for resin in game.resins
        if !resin.active
            slot = rand(0:4)
            while slot in occupied_slots; slot = rand(0:4); end
            push!(occupied_slots, slot)
            
            resin.rect.x = tree_x + 5
            resin.rect.y = 25 + (game.screenHeight/5) * slot
            resin.active = true
            return
        end
    end
end

function spawn_wind!(game::Game, tree_x::Float32, occupied_slots::Vector{Int})
    if rand(1:100) > WINDSPAWNCHANCE || game.seasonState != FALL return end
    for wind in game.winds
        if !wind.active
            slot = rand(0:4)
            while slot in occupied_slots; slot = rand(0:4); end
            push!(occupied_slots, slot)

            wind.rect.x = tree_x + 5
            wind.rect.y = 25 + (game.screenHeight/5) * slot
            wind.active = true
            return
        end
    end
end