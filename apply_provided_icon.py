#!/usr/bin/env python3
"""
Use the provided Pocket Planner icon image directly and resize to all app icon sizes.
Place your icon image as 'pocket_planner_icon.png' in the project root.
"""

from PIL import Image
import os
import sys

def apply_provided_icon():
    """Resize the provided icon image to all required sizes."""
    
    project_root = os.path.dirname(__file__)
    icon_path = os.path.join(project_root, 'pocket_planner_icon.png')
    
    # Check if image exists
    if not os.path.exists(icon_path):
        print(f"❌ File tidak ditemukan: {icon_path}")
        print("\n⚠️  Letakkan file gambar icon dengan nama 'pocket_planner_icon.png' di folder root project")
        return False
    
    # Load image
    try:
        img = Image.open(icon_path)
        print(f"✓ Gambar dimuat: {icon_path}")
        print(f"  Ukuran: {img.size}")
        
        # Convert to RGBA
        if img.mode != 'RGBA':
            img = img.convert('RGBA')
    except Exception as e:
        print(f"❌ Error: {e}")
        return False
    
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
    
    # Apply to Android
    print("\n📱 Applying to Android...")
    android_res = os.path.join(project_root, 'android', 'app', 'src', 'main', 'res')
    
    for size, folder in android_sizes:
        folder_path = os.path.join(android_res, folder)
        os.makedirs(folder_path, exist_ok=True)
        
        # Resize
        resized = img.resize((size, size), Image.Resampling.LANCZOS)
        
        # Save
        output = os.path.join(folder_path, 'ic_launcher.png')
        resized.save(output, 'PNG')
        print(f"  ✓ {size}x{size} -> {folder}/ic_launcher.png")
    
    # Apply to iOS
    print("\n🍎 Applying to iOS...")
    ios_path = os.path.join(project_root, 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
    os.makedirs(ios_path, exist_ok=True)
    
    for size, filename in ios_sizes:
        # Resize
        resized = img.resize((size, size), Image.Resampling.LANCZOS)
        
        # Save
        output = os.path.join(ios_path, filename)
        resized.save(output, 'PNG')
        print(f"  ✓ {size}x{size} -> {filename}")
    
    print("\n✅ Icon berhasil diterapkan!")
    return True

if __name__ == '__main__':
    print("🎨 Menerapkan icon Pocket Planner...\n")
    apply_provided_icon()
