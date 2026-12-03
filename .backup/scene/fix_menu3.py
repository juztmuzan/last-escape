content = open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'r').read()
# Fix indentation on offset_right line - replace double tab with single tab
content = content.replace('\t\t\toffset_right = 44.0', '\t\toffset_right = 44.0')
open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'w').write(content)
print('Fixed indentation')
