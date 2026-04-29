#!/usr/bin/env python3
"""
Create the Pocket Planner app icon with proper branding colors.
This creates a source icon that matches the design provided.
"""

from PIL import Image, ImageDraw
import os

def create_pocket_planner_icon():
    """Create Pocket Planner icon with the brand colors."""
    
    # Create a high-resolution base image (1024x1024) for maximum quality
    size = 1024
    image = Image.new('RGBA', (size, size), (240, 245, 250, 255))
    draw = ImageDraw.Draw(image)
    
    # Brand colors from the design
    dark_blue = (26, 35, 126, 255)  # Dark blue from logo
    light_blue = (100, 180, 220, 255)  # Light blue
    orange = (255, 153, 51, 255)  # Orange
    white = (255, 255, 255, 255)
    
    # Draw rounded rectangle background
    margin = 50
    radius = 100
    bbox = [(margin, margin), (size - margin, size - margin)]
    
    # Draw main background (pocket shape with rounded corners)
    draw.rounded_rectangle(bbox, radius=radius, fill=dark_blue, outline=dark_blue)
    
    # Draw inner pocket design
    inner_margin = 150
    inner_bbox = [(inner_margin, inner_margin), (size - inner_margin, size - inner_margin)]
    draw.rounded_rectangle(inner_bbox, radius=80, fill=white, outline=white)
    
    # Draw accent elements (simplified checkmark and elements from original)
    # Draw orange arc (represents the circular design element)
    arc_start = 200
    arc_end = size - 200
    draw.arc([(arc_start, arc_start), (arc_end, arc_end)], 0, 180, fill=orange, width=80)
    
    # Draw light blue element  
    accent_margin = 250
    draw.ellipse(
        [(accent_margin, accent_margin), (size - accent_margin - 100, size - accent_margin - 100)],
        fill=light_blue
    )
    
    # Save the source icon
    output_path = os.path.join(os.path.dirname(__file__), 'pocket_planner_icon_source.png')
    image.save(output_path, 'PNG')
    print(f"✓ Source icon created: {output_path}")
    return output_path

if __name__ == '__main__':
    create_pocket_planner_icon()
