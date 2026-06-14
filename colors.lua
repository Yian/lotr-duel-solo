--- Color definitions for the game including UI colors, card colors, region colors, landmarks, and skills
-- This table contains all the color constants used throughout the game for consistency
colors = {
    ["Yellow"] = Color.new(1, 206 /255, 0),
    ["Red"] = Color.new(1, 49 /255, 49 /255),
    ["Light Red"] = Color.new(1, 71 /255, 77 /255),
    ["Blue"] = Color.new(94 /255, 128 /255, 242 /255),
    ["Green"] = Color.new(80 /255, 200 /255, 120 /255),
    ["Light Green"] = Color.new(128 /255, 237 /255, 128 /255),
    ["Purple"] = Color.new(206 /255, 128 /255, 1),
    ["Pink"] = Color.new(1, 105 /255, 180 /255),
    ["Golden"] = Color.new(255 /255, 179 /255, 39 /255),
    ["Silver"] = Color.new(220 /255, 220 /255, 220 /255),
    ["Gray"] = Color.new(160 /255, 160 /255, 160 /255),
    ["Brown"] = Color.new(101 /255, 67 /255, 33 /255),
    ["Black"] = "Black",
    cards = {
        ["Skill"] = "DCDCDC", --"DBD6CE",
        ["Red"] = "F44B42",
        ["Blue"] = "598FE0",
        ["Yellow"] = "FFCE00",
        ["Green"] = "79CE58", --"77CC5F",
        ["Landmark"] = "EAE5DC",
        ["Allies"] = "72A0EA",
    },
    regions = {
        ["Lindon"] = "5FAAB2",
        ["Arnor"] = "444444",
        ["Rhovanion"] = "6CAC59",
        ["Rohan"] = "376628",
        ["Gondor"] = "32509B",
        ["Enedwaith"] = "A92F3C",
        ["Mordor"] = "B83526",
    },
    landmarks = {
        ["Barad-Dûr"] = "DB4032",
        ["Helm’s Deep"] = "6786D2",
        ["Isengard"] = "5D6D7E",
        ["Bree"] = "63D869",
        ["Erebor"] = "3498DB",
        ["Minas Tirith"] = "F39C12",
        ["Grey Havens"] = "F1C40F",
        ["The Shire"] = "27AE60",
        ["Grond"] = "34495E"
    },
    skills = {
        ["Ruse"] = "606060",
        ["Strength"] = "26AEF2",
        ["Courage"] = "E84022",
        ["Knowledge"] = "00CE6A",
        ["Leadership"] = "CC4BBA"
    },
    allies = {
        ["Sauron"] = "EE1D23",
        ["Fellowship"] = "FDE803"
    }
}

-- Function to get a color by name
function colors.getColor(name)
    return colors[name]
end

-- Function to blend two colors
function colors.blend(color1, color2, ratio)
    local r = color1.r * (1 - ratio) + color2.r * ratio
    local g = color1.g * (1 - ratio) + color2.g * ratio
    local b = color1.b * (1 - ratio) + color2.b * ratio
    return Color.new(r, g, b)
end

-- Function to lighten a color
function colors.lighten(color, amount)
    local r = math.min(color.r + amount, 1)
    local g = math.min(color.g + amount, 1)
    local b = math.min(color.b + amount, 1)
    return Color.new(r, g, b)
end

-- Function to darken a color
function colors.darken(color, amount)
    local r = math.max(color.r - amount, 0)
    local g = math.max(color.g - amount, 0)
    local b = math.max(color.b - amount, 0)
    return Color.new(r, g, b)
end

return colors