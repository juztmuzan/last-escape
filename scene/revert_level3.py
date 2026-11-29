content = open('level_3.tscn', 'r').read()

# Restore killzone position
content = content.replace('position = Vector2(363, 1250)', 'position = Vector2(363, 1172)')

# Restore portal position
content = content.replace('position = Vector2(2800, -80)', 'position = Vector2(2100, -44)')

# Restore ember positions
content = content.replace('position = Vector2(-400, 200)', 'position = Vector2(-996.00006, 235.00002)')
content = content.replace('position = Vector2(300, 900)', 'position = Vector2(-20, 971)')
content = content.replace('position = Vector2(800, 400)', 'position = Vector2(-397, 843.00006)')
content = content.replace('position = Vector2(1200, 200)', 'position = Vector2(-60, 131)')
content = content.replace('position = Vector2(1800, 600)', 'position = Vector2(1188, 125.00001)')

# Restore checkpoint positions
content = content.replace('position = Vector2(-200, -100)', 'position = Vector2(-1014, -104)')
content = content.replace('position = Vector2(1500, 300)', 'position = Vector2(362, 393)')

# Restore camera max_y
content = content.replace('max_y = 1300.0', 'max_y = 1100.0')

open('level_3.tscn', 'w').write(content)
print('Done reverting level_3.tscn')
