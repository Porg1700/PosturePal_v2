#!/bin/bash
# Generate placeholder app icons for PosturePal
# This script runs on macOS in GitHub Actions

set -e

ICONSET="PosturePal/PosturePal/Resources/Assets.xcassets/AppIcon.appiconset"
SOURCE_ICON="$ICONSET/icon_source.png"

# Check if source icon exists
if [ ! -f "$SOURCE_ICON" ]; then
    echo "No icon_source.png found, creating minimal placeholder..."
    # Create a 1024x1024 blue PNG using built-in tools
    cat > /tmp/make_icon.py << 'PYEOF'
from PIL import Image, ImageDraw
import sys

size = 1024
img = Image.new('RGBA', (size, size), (5, 26, 51, 255))  # Dark blue
draw = ImageDraw.Draw(img)

# Draw gradient-like circles
for i in range(10):
    alpha = int(255 * (1 - i/10) * 0.3)
    color = (0, int(179 * (1 - i/10)), 255, alpha)
    radius = size // 2 - i * 40
    draw.ellipse([size//2 - radius, size//2 - radius, size//2 + radius, size//2 + radius], outline=color, width=8)

# Draw headphones symbol
center = size // 2
r = size // 4
# Left ear
draw.ellipse([center - r - 20, center - r//2, center - 20, center + r//2], outline=(0, 179, 255, 255), width=12)
# Right ear
draw.ellipse([center + 20, center - r//2, center + r + 20, center + r//2], outline=(0, 179, 255, 255), width=12)
# Headband
draw.arc([center - r, center - r, center + r, center + r], -30, 210, fill=(0, 179, 255, 255), width=12)

img.save(sys.argv[1], 'PNG')
print(f"Created {sys.argv[1]}")
PYEOF

    # Try to run Python script if PIL available, otherwise create minimal PNG
    if python3 -c "import PIL" 2>/dev/null; then
        python3 /tmp/make_icon.py "$SOURCE_ICON"
    else:
        # Create minimal valid PNG using sips (built into macOS)
        # Create a 1x1 blue pixel and scale up
        echo "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==" | base64 -d > /tmp/blue.png
        sips -z 1024 1024 /tmp/blue.png --out "$SOURCE_ICON"
    fi
fi

# Generate all required sizes using sips (built into macOS)
SIZES=(
    "20:20@2x"
    "20:20@3x"
    "29:29@2x"
    "29:29@3x"
    "40:40@2x"
    "40:40@3x"
    "60:60@2x"
    "60:60@3x"
    "1024:1024@1x"
)

for entry in "${SIZES[@]}"; do
    IFS=':' read -r size name <<< "$entry"
    sips -z "$size" "$size" "$SOURCE_ICON" --out "$ICONSET/Icon-$name.png" 2>/dev/null || true
done

echo "Icons generated in $ICONSET"
ls -la "$ICONSET"/*.png 2>/dev/null | head -20