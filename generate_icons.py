#!/usr/bin/env python3
"""
Generate app icons for Android and iOS.
"""

from PIL import Image
import os
import sys

def generate_icons_from_source(source_path):
    """Generate icons from source image."""
    
    if not os.path.exists(source_path):
        print(f"Error: Source image not found at {source_path}")
        print(f"Please ensure the icon image is saved at: {source_path}")
        return False
    
    # Open source image
    try:
        source_image = Image.open(source_path)
        print(f"Source image loaded: {source_path}")
        print(f"  Image size: {source_image.size}")
        
        # Convert to RGBA
        if source_image.mode != 'RGBA':
            source_image = source_image.convert('RGBA')
    except Exception as e:
        print(f"Error loading image: {e}")
        return False
    
    project_root = os.path.dirname(__file__)
    
    # Android icon sizes (size, folder_name)
    android_configs = [
        (48, 'mipmap-mdpi'),
        (72, 'mipmap-hdpi'),
        (96, 'mipmap-xhdpi'),
        (144, 'mipmap-xxhdpi'),
        (192, 'mipmap-xxxhdpi'),
    ]
    
    # iOS icon sizes (width, height, filename)
    ios_configs = [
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
    
    print("\nGenerating Android icons...")
    for size, folder in android_configs:
        folder_path = os.path.join(project_root, 'android', 'app', 'src', 'main', 'res', folder)
        os.makedirs(folder_path, exist_ok=True)
        
        # Resize with high-quality resampling
        resized = source_image.resize((size, size), Image.Resampling.LANCZOS)
        
        # Save icon
        icon_path = os.path.join(folder_path, 'ic_launcher.png')
        resized.save(icon_path, 'PNG')
        print(f"  OK {size}x{size} -> {folder}/ic_launcher.png")
    
    print("\nGenerating iOS icons...")
    ios_base_path = os.path.join(project_root, 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
    os.makedirs(ios_base_path, exist_ok=True)
    
    for size, filename in ios_configs:
        # Resize with high-quality resampling
        resized = source_image.resize((size, size), Image.Resampling.LANCZOS)
        
        # Save icon
        icon_path = os.path.join(ios_base_path, filename)
        resized.save(icon_path, 'PNG')
        print(f"  OK {size}x{size} -> {filename}")
    
    print("\nAll icons generated successfully!")
    return True

def main():
    project_root = os.path.dirname(os.path.abspath(__file__))
    
    # Check for icon in multiple possible locations
    possible_paths = [
        os.path.join(project_root, 'icon.png'),
        os.path.join(project_root, 'pocket_planner_icon_source.png'),
        os.path.join(project_root, 'app_icon.png'),
    ]
    
    # If source path provided as argument, use it
    if len(sys.argv) > 1:
        source_image = sys.argv[1]
        if os.path.isabs(source_image):
            possible_paths.insert(0, source_image)
        else:
            possible_paths.insert(0, os.path.join(project_root, source_image))
    
    # Try to find the source image
    source_image = None
    for path in possible_paths:
        if os.path.exists(path):
            source_image = path
            break
    
    if not source_image:
        print("ERROR: Source image not found!")
        print(f"\nPlease place your icon image in one of these locations:")
        for path in possible_paths:
            print(f"  - {path}")
        print(f"\nOr run: python generate_icons.py <path_to_icon>")
        return False
    
    return generate_icons_from_source(source_image)

if __name__ == '__main__':
    success = main()
    sys.exit(0 if success else 1)
