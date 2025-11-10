mutable struct Particle
    active::Bool
    position::Vector2
    speed::Vector2
    size::Float32
    rotation::Float32
    alpha::Float32
    rotPhy::Float32 # For sine wave movement
end

mutable struct ParticleSystem <: AbstractParticleSystem
    active::Bool
    particles::Vector{Particle}
    spawnTimer::Int
    maxTime::Int
    
    ParticleSystem(count) = new(
        false, 
        [Particle(false, Vector2(0,0), Vector2(0,0), 0,0,0,0) for _ in 1:count], 
        0, 0
    )
end

function update_particle_system!(ps::ParticleSystem, game::Game, speed_x, speed_y)
    if !ps.active return end

    ps.spawnTimer += 1
    if ps.spawnTimer > ps.maxTime
        for p in ps.particles
            if !p.active
                p.active = true
                p.position = Vector2(rand(0:game.screenWidth+200), -10)
                p.size = rand(0.3:0.1:0.9)
                p.rotation = Float32(rand(0:360))
                p.alpha = 1.0
                p.rotPhy = Float32(rand(0:180))
                break
            end
        end
        ps.spawnTimer = 0
        ps.maxTime = rand(5:20)
    end
    
    for p in ps.particles
        if p.active
            p.position.y += speed_y * game.speedMod
            p.position.x -= speed_x * game.speedMod
            p.rotation += 0.5
            if p.position.y > game.screenHeight p.active = false end
        end
    end
end

function draw_particle_system(ps::ParticleSystem, game::Game, sprite::Rectangle, color::Color)
    if !ps.active return end
    for p in ps.particles
        if p.active
            DrawTexturePro(game.atlas01, sprite, 
                Rectangle(p.position.x, p.position.y, sprite.width * p.size, sprite.height * p.size),
                Vector2((sprite.width * p.size) / 2, (sprite.height * p.size) / 2),
                p.rotation, Fade(color, p.alpha))
        end
    end
end