content = open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'r').read()
# Replace the broken lines
content = content.replace('offset_top = 75.0offset_right = 44.0', 'offset_top = 45.0\n\t\toffset_right = 44.0')
content = content.replace('offset_bottom = 108.0', 'offset_bottom = 78.0')
open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'w').write(content)
print('Fixed main_menu.tscn v2')
