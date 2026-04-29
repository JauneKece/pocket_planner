#!/usr/bin/env python3
"""
Simple script to resize the provided Pocket Planner icon to all required sizes.
"""

from PIL import Image
import os

def apply_icon(source_image_path):
    """Resize icon to all required sizes for Android and iOS."""
    
    if not os.path.exists(source_image_path):
        print(f"❌ Gambar tidak ditemukan: {source_image_path}")
        return False
    
    # Buka gambar
    try:
        img = Image.open(source_image_path)
        print(f"✓ Gambar dimuat: {source_image_path}")
        print(f"  Ukuran: {img.size}")
        
        # Convert ke RGBA jika perlu
        if img.mode != 'RGBA':
            img = img.convert('RGBA')
    except Exception as e:
        print(f"❌ Error membaca gambar: {e}")
        return False
    
    project_root = os.path.dirname(__file__)
    
    # Ukuran Android
    android_sizes = [
        (48, 'mipmap-mdpi'),
        (72, 'mipmap-hdpi'),
        (96, 'mipmap-xhdpi'),
        (144, 'mipmap-xxhdpi'),
        (192, 'mipmap-xxxhdpi'),
    ]
    
    # Ukuran iOS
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
    
    # Generate Android icons
    print("\n📱 Generating Android icons...")
    android_res_path = os.path.join(project_root, 'android', 'app', 'src', 'main', 'res')
    
    for size, folder in android_sizes:
        folder_path = os.path.join(android_res_path, folder)
        os.makedirs(folder_path, exist_ok=True)
        
        # Resize
        resized = img.resize((size, size), Image.Resampling.LANCZOS)
        
        # Simpan
        output_path = os.path.join(folder_path, 'ic_launcher.png')
        resized.save(output_path, 'PNG')
        print(f"  ✓ {size}x{size} -> {folder}/ic_launcher.png")
    
    # Generate iOS icons
    print("\n🍎 Generating iOS icons...")
    ios_icon_path = os.path.join(
        project_root, 
        'ios', 
        'Runner', 
        'Assets.xcassets', 
        'AppIcon.appiconset'
    )
    os.makedirs(ios_icon_path, exist_ok=True)
    
    for size, filename in ios_sizes:
        # Resize
        resized = img.resize((size, size), Image.Resampling.LANCZOS)
        
        # Simpan
        output_path = os.path.join(ios_icon_path, filename)
        resized.save(output_path, 'PNG')
        print(f"  ✓ {size}x{size} -> {filename}")
    
    print("\n✅ Selesai! Icon sudah digenerate untuk semua ukuran.")
    print("\nLangkah selanjutnya:")
    print("  flutter clean")
    print("  flutter pub get")
    print("  flutter run")
    
    return True

if __name__ == '__main__':
    # Gunakan image dari attachment
    source = os.path.join(os.path.dirname(__file__), 'pocket_planner_icon.png')
    apply_icon(source)
