#!/bin/sh
set -e
sed -i 's/forma propia de vivir el golf/una forma propia de vivir cada día/g' newmod-web/index.html
sed -i 's/una una forma/una forma/g' newmod-web/index.html
sed -i 's/The Art of the Game/The Art of Everyday/g' newmod-web/index.html
sed -i 's/heritage golf, quiet luxury/modern lifestyle, quiet luxury/g' newmod-web/src/styles.css
