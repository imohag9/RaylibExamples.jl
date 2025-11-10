"""
Linear interpolation for animation values.
Corresponds to: LinearEaseIn in C code.
"""
function linear_ease_in(t::Real, b::Real, c::Real, d::Real)
    return c * t / d + b
end

"""
Bouncing ease-out function for UI animations.
Corresponds to: BounceEaseOut in C code.
"""
function bounce_ease_out(t::Real, b::Real, c::Real, d::Real)
    t /= d
    if t < (1/2.75)
        return c * (7.5625 * t * t) + b
    elseif t < (2/2.75)
        t -= (1.5/2.75)
        return c * (7.5625 * t * t + 0.75) + b
    elseif t < (2.5/2.75)
        t -= (2.25/2.75)
        return c * (7.5625 * t * t + 0.9375) + b
    else
        t -= (2.625/2.75)
        return c * (7.5625 * t * t + 0.984375) + b
    end
end

"""
Smoothly interpolates between two colors over a duration.
Corresponds to: ColorTransition in C code.
"""
function color_transition(initial::Color, final::Color, counter::Int, duration::Int)
    r = linear_ease_in(counter, Float32(initial.r), Float32(final.r - initial.r), Float32(duration))
    g = linear_ease_in(counter, Float32(initial.g), Float32(final.g - initial.g), Float32(duration))
    b = linear_ease_in(counter, Float32(initial.b), Float32(final.b - initial.b), Float32(duration))
    return Color(round(UInt8, clamp(r, 0, 255)), round(UInt8, clamp(g, 0, 255)), round(UInt8, clamp(b, 0, 255)), 255)
end