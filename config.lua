Config = {}
Config.ProcessingTimes = {
["marjuana"] = 20,
["hashish"] = 20,
["cocaina"] = 20,
["mdma"] = 20,
["speedball"] = 20
}
Config.ItemQuantities = {
["marjuana"] = { collect = {min = 6, max = 9}, process = 4 },
["hashish"] = { collect = {min = 6, max = 9}, process = 4 },
["cocaina"] = { collect = {min = 6, max = 9}, process = 4 },
["mdma"] = { collect = {min = 6, max = 9}, process = 4 },
["speedball"] = {
process = {
mdma = 4,
cocaina_processata = 4
}
}
}
Config.Locations = {
["marjuana"] = {
collect = vector3(-1165.08, -2022.84, 13.16),
process = vector3(-102.6, 1910.28, 196.92),
marker = {
textureDict = "drugs",
textureName = "weed",
size = vector3(1.8, 0.8, 0.8),
color = { r = 255, g = 255, b = 255, a = 200 }
}
},
["hashish"] = {
collect = vector3(1511.04, -2135.28, 76.56),
process = vector3(52.24, -2682.24, 6.0),
marker = {
textureDict = "drugs",
textureName = "hashish",
size = vector3(1.8, 0.8, 0.8),
color = { r = 139, g = 69, b = 19, a = 200 }
}
},
["cocaina"] = {
collect = vector3(2575.64, 4648.64, 34.04),
process = vector3(-1150.32, 4940.64, 222.28),
marker = {
textureDict = "drugs",
textureName = "cocaine",
size = vector3(1.8, 0.8, 0.8),
color = { r = 255, g = 255, b = 255, a = 200 }
}
},
["mdma"] = {
collect = vector3(435.4, 6456.84, 28.76),
process = vector3(3817.36, 4441.76, 2.8),
marker = {
textureDict = "drugs",
textureName = "mdma",
size = vector3(1.8, 0.8, 0.8),
color = { r = 255, g = 20, b = 147, a = 200 }
}
},
["speedball"] = {
process = vector3(45.68, 3704.48, 39.76),
marker = {
textureDict = "drugs",
textureName = "speedball",
size = vector3(1.8, 0.8, 0.8),
color = { r = 255, g = 165, b = 0, a = 200 }
}
}
}

Config.MarkerSettings = {
type = 9,
drawDistance = 15.0,
interactionDistance = 2.0
}
Config.Items = {
["cocaina"] = {
label = "Cocaina",
weight = 10,
stack = true,
close = true,
client = {
image = 'cocaina.png',
},
},
["cocaina_processata"] = {
label = "Cocaina Lavorata",
weight = 10,
stack = true,
close = true,
client = {
image = 'cocaina_processata.png',
},
},
["marjuana"] = {
label = "Marjuana",
weight = 10,
stack = true,
close = true,
client = {
image = 'marijuana.png',
},
},
["marjuana_processata"] = {
label = "Marjuana Lavorata",
weight = 10,
stack = true,
close = true,
client = {
image = 'marijuana_processata.png',
},
},
["mdma"] = {
label = "MDMA",
weight = 10,
stack = true,
close = true,
client = {
image = 'mdma.png',
},
},
["mdma_processata"] = {
label = "MDMA Lavorata",
weight = 10,
stack = true,
close = true,
client = {
image = 'mdma.png',
},
},
["speedball"] = {
label = "Speedball",
weight = 10,
stack = true,
close = true,
client = {
image = 'speedball.png',
},
}
}