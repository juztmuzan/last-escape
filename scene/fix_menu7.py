content = open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'r').read()
# Remove all leading tabs from property lines (lines inside node blocks)
lines = content.split('\n')
fixed = []
for line in lines:
    if line.startswith('\t'):
        fixed.append(line.lstrip('\t'))
    else:
        fixed.append(line)
content = '\n'.join(fixed)
open('C:/Users/YUF/Documents/game-uas-bk/last-escape/scene/main_menu.tscn', 'w').write(content)
print('Removed all tabs from main_menu.tscn')
