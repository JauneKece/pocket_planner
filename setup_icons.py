#!/usr/bin/env python3
"""
Create Pocket Planner icon from scratch based on the provided design,
then generate all icon sizes for Android and iOS.
"""

from PIL import Image, ImageDraw
import os
import math

def create_pocket_planner_icon():
    """Create the Pocket Planner icon matching the provided design."""
    
    # Create high-quality source (1024x1024)
    size = 1024
    image = Image.new('RGBA', (size, size), (240, 245, 250, 255))
    draw = ImageDraw.Draw(image)
    
    # Colors from the design
    dark_navy = (11, 42, 82, 255)      # Dark pocket color
    light_blue = (74, 160, 215, 255)   # Bright blue arc
    orange = (255, 157, 61, 255)       # Orange arc
    white = (255, 255, 255, 255)       # White paper
    green_check = (76, 175, 80, 255)   # Green checkmark
    
    # Draw dark blue pocket background
    padding = 40
    pocket_box = [(padding, padding), (size - padding, size - padding)]
    draw.rounded_rectangle(pocket_box, radius=120, fill=dark_navy)
    
    # Draw white paper/card inside
    paper_padding = 160
    paper_box = [(paper_padding, paper_padding), (size - paper_padding, size - paper_padding)]
    draw.rounded_rectangle(paper_box, radius=80, fill=white)
    
    # Draw orange arc (top-left to top-right)
    arc_box = [(150, 100), (size - 150, 400)]
    draw.arc(arc_box, 0, 180, fill=orange, width=100)
    
    # Draw light blue arc (complementary)
    light_arc_box = [(100, 50), (size - 100, 450)]
    draw.arc(light_arc_box, 180, 360, fill=light_blue, width=90)
    
    # Draw small clock icon (circle with lines)
    clock_x, clock_y = 320, 380
    clock_radius = 40
    draw.ellipse(
        [(clock_x - clock_radius, clock_y - clock_radius),
         (clock_x + clock_radius, clock_y + clock_radius)],
        outline=dark_navy, width=8
    )
    # Clock hands
    draw.line([(clock_x, clock_y), (clock_x, clock_y - 30)], fill=dark_navy, width=6)
    draw.line([(clock_x, clock_y), (clock_x + 20, clock_y)], fill=dark_navy, width=6)
    
    # Draw checkbox with checkmark
    check_x, check_y = 520, 340
    check_size = 80
    draw.rectangle(
        [(check_x, check_y), (check_x + check_size, check_y + check_size)],
        outline=dark_navy, width=8
    )
    # Checkmark
    draw.line(
        [(check_x + 20, check_y + 50),
         (check_x + 40, check_y + 70),
         (check_x + 70, check_y + 30)],
        fill=green_check, width=12
    )
    
    # Draw calendar grid
    grid_start_x, grid_start_y = 320, 480
    grid_size = 200
    cell_size = 50
    
    for i in range(3):
        for j in range(3):
            x = grid_start_x + i * cell_size
            y = grid_start_y + j * cell_size
            draw.rectangle([(x, y), (x + cell_size - 5, y + cell_size - 5)], outline=dark_navy, width=3)
    
    # Draw colored dots (orange, blue, green - priority indicators)
    dots = [
        (280, 740, orange),
        (340, 740, light_blue),
        (400, 740, green_check),
    ]
    for x, y, color in dots:
        draw.ellipse([(x - 15, y - 15), (x + 15, y + 15)], fill=color)
    
    return image

def resize_and_apply(image):
    """Resize image to all required sizes and save to Android/iOS folders."""
    
    project_root = os.path.dirname(__file__)
    
    # Android sizes
    android_sizes = [
        (48, 'mipmap-mdpi'),
        (72, 'mipmap-hdpi'),
        (96, 'mipmap-xhdpi'),
        (144, 'mipmap-xxhdpi'),
        (192, 'mipmap-xxxhdpi'),
    ]
    
    # iOS sizes
    ios_sizes = [
        (20, 'Icon-App-20x20@1x.png'),
        (40, 'Icon-App-20x20@2x.png'),
        (60, 'Icon-App-20x20@3x.png'),
        (29, 'Icon-App-29x29@1x.png'),
        (58, 'Icon-App-29x29@2x.png'),
        (87, 'Icon-App-29x29@3x.png'),
        (40, 'Icon-App-40x40@1x.png'),
        (80, 'Icon-App-40x40@2x.png'),
        (120, 'Icon-App-40x40@3x.png'),
        (120, 'Icon-App-60x60@2x.png'),
        (180, 'Icon-App-60x60@3x.png'),
        (76, 'Icon-App-76x76@1x.png'),
        (152, 'Icon-App-76x76@2x.png'),
        (167, 'Icon-App-83.5x83.5@2x.png'),
        (1024, 'Icon-App-1024x1024@1x.png'),
    ]
    
    # Generate Android
    print("\n📱 Generate Android icons...")
    android_res = os.path.join(project_root, 'android', 'app', 'src', 'main', 'res')
    
    for size, folder in android_sizes:
        folder_path = os.path.join(android_res, folder)
        os.makedirs(folder_path, exist_ok=True)
        
        resized = image.resize((size, size), Image.Resampling.LANCZOS)
        output = os.path.join(folder_path, 'ic_launcher.png')
        resized.save(output, 'PNG')
        print(f"  ✓ {size}x{size} -> {folder}/ic_launcher.png")
    
    # Generate iOS
    print("\n🍎 Generate iOS icons...")
    ios_path = os.path.join(project_root, 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
    os.makedirs(ios_path, exist_ok=True)
    
    for size, filename in ios_sizes:
        resized = image.resize((size, size), Image.Resampling.LANCZOS)
        output = os.path.join(ios_path, filename)
        resized.save(output, 'PNG')
        print(f"  ✓ {size}x{size} -> {filename}")
    
    print("\n✅ Icon selesai dibuat!")
    return True

if __name__ == '__main__':
    print("🎨 Creating Pocket Planner icon...")
    icon = create_pocket_planner_icon()
    
    print("📦 Applying to Android & iOS...")
    if resize_and_apply(icon):
        print("\n🚀 Langkah selanjutnya:")
        print("   flutter clean")
        print("   flutter pub get")
        print("   flutter run")
