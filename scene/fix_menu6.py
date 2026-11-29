content = open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'r').read()
lines = content.split('\n')
# Fix lines 34-48 (indices 33-47): ensure single tab indentation for btn_keluar properties
for i in range(33, 48):
    # Strip any existing leading whitespace, add single tab
    lines[i] = '\t' + lines[i].lstrip()
content = '\n'.join(lines)
open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'w').write(content)
print('Fixed all btn_keluar property indentation')
