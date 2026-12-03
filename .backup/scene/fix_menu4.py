lines = open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'r').readlines()
# Fix line 43 (index 42) - replace with proper single-tab indentation
lines[42] = '\t\toffset_right = 44.0\n'
open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'w').writelines(lines)
print('Fixed line 43')
