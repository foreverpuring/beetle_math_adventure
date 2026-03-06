#!/usr/bin/env python3
"""Generate app icon for Beetle Math Adventure.

Draws a cute legendary beetle character with math symbols
on a vibrant gradient background. Outputs a 1024x1024 PNG.
"""

from PIL import Image, ImageDraw, ImageFont
import math
import os

SIZE = 1024
CENTER = SIZE // 2


def lerp_color(c1, c2, t):
    """Linearly interpolate between two RGB colors."""
    return tuple(int(a + (b - a) * t) for a, b in zip(c1, c2))


def draw_gradient_bg(draw):
    """Draw a radial gradient background (deep purple -> indigo -> teal hints)."""
    for y in range(SIZE):
        for x in range(SIZE):
            # Distance from center, normalized
            dx = (x - CENTER) / CENTER
            dy = (y - CENTER) / CENTER
            dist = math.sqrt(dx * dx + dy * dy)
            dist = min(dist, 1.0)

            # Radial gradient: center bright, edges dark
            inner = (106, 27, 154)   # Deep purple
            mid = (26, 35, 126)      # Indigo
            outer = (13, 71, 161)    # Dark blue

            if dist < 0.5:
                t = dist / 0.5
                color = lerp_color(inner, mid, t)
            else:
                t = (dist - 0.5) / 0.5
                color = lerp_color(mid, outer, t)

            draw.point((x, y), fill=color)


def draw_gradient_bg_fast(img):
    """Fast gradient using line-based approach."""
    draw = ImageDraw.Draw(img)

    # Draw concentric circles for radial gradient
    inner = (139, 69, 186)    # Bright purple center
    mid = (63, 39, 145)       # Mid purple
    outer = (20, 30, 100)     # Dark indigo edge

    max_r = int(SIZE * 0.72)
    for r in range(max_r, 0, -1):
        t = 1.0 - (r / max_r)
        if t < 0.5:
            color = lerp_color(outer, mid, t / 0.5)
        else:
            color = lerp_color(mid, inner, (t - 0.5) / 0.5)
        bbox = [CENTER - r, CENTER - r, CENTER + r, CENTER + r]
        draw.ellipse(bbox, fill=color)


def draw_glow(draw, cx, cy, radius, color, alpha_max=80):
    """Draw a soft glow effect."""
    for r in range(radius, 0, -2):
        t = r / radius
        alpha = int(alpha_max * (1 - t))
        glow_color = (*color, alpha)
        bbox = [cx - r, cy - r, cx + r, cy + r]
        draw.ellipse(bbox, fill=color)


def draw_beetle_body(draw, cx, cy, scale=1.0):
    """Draw the beetle's body (shell)."""
    # Body dimensions
    bw = int(220 * scale)
    bh = int(250 * scale)

    # Rainbow shell using sweep gradient approximation
    colors_ring = [
        (224, 64, 251),   # Pink-purple
        (124, 77, 255),   # Purple
        (68, 138, 255),   # Blue
        (24, 255, 255),   # Cyan
        (105, 240, 174),  # Green
        (255, 235, 59),   # Yellow
        (255, 145, 0),    # Orange
        (255, 82, 82),    # Red
        (224, 64, 251),   # Back to pink
    ]

    # Draw body oval
    body_bbox = [cx - bw, cy - bh, cx + bw, cy + bh]

    # Outer glow (amber)
    for i in range(20, 0, -1):
        glow_alpha = 40 - i * 2
        expand = i * 3
        glow_bbox = [
            cx - bw - expand, cy - bh - expand,
            cx + bw + expand, cy + bh + expand
        ]
        draw.ellipse(glow_bbox, fill=(255, 215, 0))

    # Body base - sweep gradient approximation with segments
    num_segments = 36
    for seg in range(num_segments):
        angle_start = seg * 360 / num_segments
        angle_end = (seg + 1) * 360 / num_segments

        # Color interpolation
        color_idx = seg / num_segments * (len(colors_ring) - 1)
        idx = int(color_idx)
        frac = color_idx - idx
        if idx >= len(colors_ring) - 1:
            idx = len(colors_ring) - 2
            frac = 1.0
        color = lerp_color(colors_ring[idx], colors_ring[idx + 1], frac)

        draw.pieslice(body_bbox, angle_start, angle_end, fill=color)

    # Inner body overlay for depth
    inner_bbox = [cx - bw + 30, cy - bh + 30, cx + bw - 30, cy + bh - 30]
    draw.ellipse(inner_bbox, fill=(80, 30, 120))

    # Re-draw rainbow but smaller for the actual shell look
    inner2 = [cx - bw + 20, cy - bh + 20, cx + bw - 20, cy + bh - 20]
    for seg in range(num_segments):
        angle_start = seg * 360 / num_segments
        angle_end = (seg + 1) * 360 / num_segments
        color_idx = seg / num_segments * (len(colors_ring) - 1)
        idx = int(color_idx)
        frac = color_idx - idx
        if idx >= len(colors_ring) - 1:
            idx = len(colors_ring) - 2
            frac = 1.0
        color = lerp_color(colors_ring[idx], colors_ring[idx + 1], frac)
        draw.pieslice(inner2, angle_start, angle_end, fill=color)

    # Shell highlight (white sheen top-left)
    highlight_bbox = [cx - bw + 40, cy - bh + 30, cx - 20, cy - 40]
    draw.ellipse(highlight_bbox, fill=(255, 255, 255, 100))

    # Gold border
    draw.ellipse(body_bbox, outline=(255, 215, 0), width=6)

    # Center line on shell
    draw.line([(cx, cy - bh + 15), (cx, cy + bh - 15)], fill=(100, 40, 30), width=4)

    # Sparkle dots on body
    sparkles = [
        (cx - 80, cy - 80), (cx + 60, cy - 100),
        (cx - 100, cy + 50), (cx + 80, cy + 60),
        (cx - 40, cy - 40), (cx + 30, cy + 30),
    ]
    for sx, sy in sparkles:
        draw.ellipse([sx - 6, sy - 6, sx + 6, sy + 6], fill=(255, 255, 255))
        draw.ellipse([sx - 3, sy - 3, sx + 3, sy + 3], fill=(255, 255, 240))


def draw_beetle_head(draw, cx, cy, scale=1.0):
    """Draw beetle's cute head."""
    hr = int(130 * scale)  # head radius

    # Head (purple gradient)
    head_bbox = [cx - hr, cy - hr, cx + hr, cy + hr]

    # Glow around head
    for i in range(10, 0, -1):
        expand = i * 2
        draw.ellipse(
            [cx - hr - expand, cy - hr - expand, cx + hr + expand, cy + hr + expand],
            fill=(171, 71, 188)
        )

    # Head fill - gradient from light to dark purple
    draw.ellipse(head_bbox, fill=(142, 36, 170))

    # Head highlight
    hl_bbox = [cx - hr + 20, cy - hr + 15, cx + 10, cy - 20]
    draw.ellipse(hl_bbox, fill=(180, 80, 200))

    # Head sheen
    sheen_bbox = [cx - hr + 30, cy - hr + 20, cx - 20, cy - hr + 55]
    draw.ellipse(sheen_bbox, fill=(210, 140, 230))


def draw_beetle_eyes(draw, cx, cy, scale=1.0):
    """Draw big cute eyes."""
    eye_offset_x = int(45 * scale)
    eye_y = cy

    for side in [-1, 1]:
        ex = cx + side * eye_offset_x
        ey = eye_y

        # Eye white (large oval)
        ew = int(40 * scale)
        eh = int(48 * scale)
        draw.ellipse([ex - ew, ey - eh, ex + ew, ey + eh], fill=(255, 255, 255))

        # Pupil
        pr = int(22 * scale)
        draw.ellipse([ex - pr + 5, ey - pr + 3, ex + pr + 5, ey + pr + 3], fill=(20, 20, 20))

        # Eye highlight (top-left)
        hlr = int(10 * scale)
        draw.ellipse([ex - hlr - 2, ey - hlr - 10, ex + hlr - 2, ey + hlr - 10], fill=(255, 255, 255))

        # Small highlight
        sr = int(5 * scale)
        draw.ellipse([ex + 8 - sr, ey + 5 - sr, ex + 8 + sr, ey + 5 + sr], fill=(255, 255, 255))

    # Cheek blush
    blush_r = int(20 * scale)
    for side in [-1, 1]:
        bx = cx + side * int(65 * scale)
        by = cy + int(30 * scale)
        draw.ellipse(
            [bx - blush_r, by - blush_r, bx + blush_r, by + blush_r],
            fill=(255, 128, 171)
        )


def draw_beetle_mouth(draw, cx, cy, scale=1.0):
    """Draw a cute smile."""
    mouth_w = int(25 * scale)
    mouth_y = cy + int(40 * scale)

    # Simple curved smile using arc
    draw.arc(
        [cx - mouth_w, mouth_y - 10, cx + mouth_w, mouth_y + 15],
        0, 180,
        fill=(100, 40, 60), width=4
    )


def draw_beetle_horn(draw, cx, cy, scale=1.0):
    """Draw Y-shaped horn (legendary style with crown)."""
    # Y-shaped horn
    horn_base_y = cy - int(115 * scale)
    horn_top = horn_base_y - int(130 * scale)

    # Main horn trunk
    points_left = [
        (cx - 12, horn_base_y),
        (cx - 20, horn_base_y - 60),
        (cx - 45, horn_top - 10),    # Left branch tip
        (cx - 30, horn_base_y - 70),
        (cx, horn_top),                # Center tip
        (cx + 30, horn_base_y - 70),
        (cx + 45, horn_top - 10),     # Right branch tip
        (cx + 20, horn_base_y - 60),
        (cx + 12, horn_base_y),
    ]

    # Gold horn
    draw.polygon(points_left, fill=(255, 215, 0))
    draw.polygon(points_left, outline=(184, 134, 11), width=3)

    # Horn highlight
    draw.line([(cx - 5, horn_base_y - 30), (cx, horn_top + 20)],
              fill=(255, 255, 200), width=4)

    # Crown on top of head
    crown_y = cy - int(105 * scale)
    crown_points = [
        (cx - 55, crown_y + 15),
        (cx - 40, crown_y - 15),
        (cx - 20, crown_y + 5),
        (cx, crown_y - 35),
        (cx + 20, crown_y + 5),
        (cx + 40, crown_y - 15),
        (cx + 55, crown_y + 15),
    ]
    draw.polygon(crown_points, fill=(255, 215, 0))
    draw.polygon(crown_points, outline=(255, 165, 0), width=2)

    # Crown jewels
    draw.ellipse([cx - 8, crown_y - 28, cx + 8, crown_y - 12], fill=(233, 30, 99))
    draw.ellipse([cx - 4, crown_y - 26, cx + 1, crown_y - 20], fill=(255, 200, 220))

    # Side jewels
    draw.ellipse([cx - 35, crown_y - 10, cx - 23, crown_y + 2], fill=(33, 150, 243))
    draw.ellipse([cx + 23, crown_y - 10, cx + 35, crown_y + 2], fill=(33, 150, 243))


def draw_beetle_legs(draw, cx, cy, scale=1.0):
    """Draw short cute legs."""
    leg_color = (106, 27, 154)  # Purple

    # 4 legs (2 back, 2 front visible)
    leg_positions = [
        (cx - 170, cy + 100, -15),   # Back left
        (cx + 170, cy + 100, 15),    # Back right
        (cx - 190, cy + 50, -25),    # Front left
        (cx + 190, cy + 50, 25),     # Front right
    ]

    for lx, ly, angle in leg_positions:
        # Stubby rounded leg
        leg_w = 35
        leg_h = 55
        draw.rounded_rectangle(
            [lx - leg_w, ly - 10, lx + leg_w, ly + leg_h],
            radius=18,
            fill=leg_color,
            outline=(80, 20, 120),
            width=2
        )


def draw_math_symbols(draw, size):
    """Draw math symbols around the beetle."""
    try:
        font_large = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 72)
        font_small = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 56)
    except (OSError, IOError):
        font_large = ImageFont.load_default()
        font_small = font_large

    symbols = [
        ("+", 120, 140, font_large, (255, 235, 59)),
        ("-", 850, 160, font_large, (105, 240, 174)),
        ("×", 130, 820, font_large, (68, 138, 255)),
        ("÷", 860, 800, font_large, (255, 145, 0)),
        ("=", 180, 480, font_small, (255, 82, 82)),
        ("1", 830, 490, font_small, (224, 64, 251)),
        ("2", 90, 620, font_small, (24, 255, 255)),
        ("3", 900, 650, font_small, (255, 215, 0)),
    ]

    for text, x, y, font, color in symbols:
        # Glow behind symbol
        for offset in range(8, 0, -1):
            glow_color = (*color[:3], )
            draw.text((x - offset, y), text, font=font, fill=glow_color)
            draw.text((x + offset, y), text, font=font, fill=glow_color)
            draw.text((x, y - offset), text, font=font, fill=glow_color)
            draw.text((x, y + offset), text, font=font, fill=glow_color)

        # Main symbol
        draw.text((x, y), text, font=font, fill=color)

        # White highlight
        draw.text((x - 1, y - 1), text, font=font, fill=(255, 255, 255))


def draw_sparkle_stars(draw):
    """Draw decorative sparkle stars."""
    stars = [
        (200, 90, 15), (780, 100, 12), (100, 350, 10),
        (920, 380, 13), (160, 720, 11), (870, 720, 14),
        (500, 80, 10), (520, 920, 12),
    ]

    for sx, sy, sr in stars:
        # 4-pointed star
        points = []
        for i in range(8):
            angle = i * math.pi / 4
            r = sr if i % 2 == 0 else sr * 0.35
            px = sx + math.cos(angle) * r
            py = sy + math.sin(angle) * r
            points.append((px, py))

        draw.polygon(points, fill=(255, 255, 255))
        # Glow
        draw.ellipse(
            [sx - sr // 2, sy - sr // 2, sx + sr // 2, sy + sr // 2],
            fill=(255, 255, 220)
        )


def generate_icon():
    """Generate the full app icon."""
    img = Image.new('RGB', (SIZE, SIZE), (20, 30, 100))
    draw = ImageDraw.Draw(img)

    # 1. Gradient background
    draw_gradient_bg_fast(img)
    draw = ImageDraw.Draw(img)

    # 2. Sparkle stars in background
    draw_sparkle_stars(draw)

    # 3. Math symbols
    draw_math_symbols(draw, SIZE)

    # 4. Beetle legs (behind body)
    beetle_cx = CENTER
    beetle_cy = CENTER + 60
    draw_beetle_legs(draw, beetle_cx, beetle_cy)

    # 5. Beetle body (rainbow shell)
    draw_beetle_body(draw, beetle_cx, beetle_cy + 40)

    # 6. Beetle head
    head_cy = beetle_cy - 200
    draw_beetle_head(draw, beetle_cx, head_cy)

    # 7. Horn & crown
    draw_beetle_horn(draw, beetle_cx, head_cy)

    # 8. Eyes
    draw_beetle_eyes(draw, beetle_cx, head_cy)

    # 9. Mouth
    draw_beetle_mouth(draw, beetle_cx, head_cy)

    # Save
    output_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'assets', 'app_icon.png')
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    img.save(output_path, 'PNG')
    print(f"Icon saved to {output_path}")
    return output_path


def generate_all_sizes(master_path):
    """Generate all iOS and Android icon sizes from master."""
    master = Image.open(master_path)

    base_dir = os.path.dirname(os.path.dirname(__file__))

    # iOS icons
    ios_dir = os.path.join(base_dir, 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
    ios_sizes = {
        'Icon-App-20x20@1x.png': 20,
        'Icon-App-20x20@2x.png': 40,
        'Icon-App-20x20@3x.png': 60,
        'Icon-App-29x29@1x.png': 29,
        'Icon-App-29x29@2x.png': 58,
        'Icon-App-29x29@3x.png': 87,
        'Icon-App-40x40@1x.png': 40,
        'Icon-App-40x40@2x.png': 80,
        'Icon-App-40x40@3x.png': 120,
        'Icon-App-60x60@2x.png': 120,
        'Icon-App-60x60@3x.png': 180,
        'Icon-App-76x76@1x.png': 76,
        'Icon-App-76x76@2x.png': 152,
        'Icon-App-83.5x83.5@2x.png': 167,
        'Icon-App-1024x1024@1x.png': 1024,
    }

    for filename, px_size in ios_sizes.items():
        resized = master.resize((px_size, px_size), Image.LANCZOS)
        resized.save(os.path.join(ios_dir, filename), 'PNG')
        print(f"  iOS: {filename} ({px_size}x{px_size})")

    # Android icons
    android_sizes = {
        'mipmap-mdpi': 48,
        'mipmap-hdpi': 72,
        'mipmap-xhdpi': 96,
        'mipmap-xxhdpi': 144,
        'mipmap-xxxhdpi': 192,
    }

    for folder, px_size in android_sizes.items():
        android_dir = os.path.join(base_dir, 'android', 'app', 'src', 'main', 'res', folder)
        os.makedirs(android_dir, exist_ok=True)
        resized = master.resize((px_size, px_size), Image.LANCZOS)
        resized.save(os.path.join(android_dir, 'ic_launcher.png'), 'PNG')
        print(f"  Android: {folder}/ic_launcher.png ({px_size}x{px_size})")


if __name__ == '__main__':
    master = generate_icon()
    print("\nGenerating all platform sizes...")
    generate_all_sizes(master)
    print("\nDone! All icons generated.")
