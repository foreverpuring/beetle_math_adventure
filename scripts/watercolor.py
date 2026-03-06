#!/usr/bin/env python3
"""Transform gallery photos into storybook watercolor style illustrations."""

import cv2
import numpy as np
from PIL import Image, ImageEnhance, ImageFilter
import os
import glob


def cv2_to_pil(cv2_img):
    return Image.fromarray(cv2.cvtColor(cv2_img, cv2.COLOR_BGR2RGB))


def pil_to_cv2(pil_img):
    return cv2.cvtColor(np.array(pil_img), cv2.COLOR_RGB2BGR)


def apply_watercolor(input_path, output_path):
    img = cv2.imread(input_path)
    if img is None:
        print(f"  ERROR: Cannot read {input_path}")
        return

    h, w = img.shape[:2]

    # --- Stage 1: Bilateral filter cascade (smooths while preserving edges) ---
    smooth = img.copy()
    for _ in range(7):
        smooth = cv2.bilateralFilter(smooth, 9, 75, 75)

    # --- Stage 2: Edge detection for ink-line effect ---
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    gray_blur = cv2.medianBlur(gray, 7)
    edges = cv2.adaptiveThreshold(
        gray_blur, 255,
        cv2.ADAPTIVE_THRESH_MEAN_C,
        cv2.THRESH_BINARY,
        blockSize=9,
        C=2
    )
    edges_color = cv2.cvtColor(edges, cv2.COLOR_GRAY2BGR)

    # --- Stage 3: Combine smooth + edges ---
    watercolor = cv2.bitwise_and(smooth, edges_color)

    # --- Stage 4: Color quantization (reduce palette for illustration feel) ---
    data = watercolor.reshape((-1, 3)).astype(np.float32)
    criteria = (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 20, 1.0)
    _, labels, centers = cv2.kmeans(data, 24, None, criteria, 10, cv2.KMEANS_RANDOM_CENTERS)
    centers = np.uint8(centers)
    quantized = centers[labels.flatten()].reshape(watercolor.shape)

    # --- Stage 5: Blend quantized with watercolor for softer look ---
    blended = cv2.addWeighted(watercolor, 0.55, quantized, 0.45, 0)

    # --- Stage 6: PIL post-processing for warmth & storybook feel ---
    pil_img = cv2_to_pil(blended)

    pil_img = pil_img.filter(ImageFilter.SMOOTH_MORE)

    enhancer = ImageEnhance.Color(pil_img)
    pil_img = enhancer.enhance(1.4)

    enhancer = ImageEnhance.Brightness(pil_img)
    pil_img = enhancer.enhance(1.08)

    enhancer = ImageEnhance.Contrast(pil_img)
    pil_img = enhancer.enhance(0.92)

    # --- Stage 7: Warm tint overlay (storybook warmth) ---
    warm_overlay = Image.new('RGB', pil_img.size, (255, 245, 225))
    pil_img = Image.blend(pil_img, warm_overlay, 0.08)

    # --- Stage 8: Soft paper texture simulation ---
    np_img = np.array(pil_img).astype(np.float32)
    noise = np.random.normal(0, 3, np_img.shape).astype(np.float32)
    np_img = np.clip(np_img + noise, 0, 255).astype(np.uint8)
    pil_img = Image.fromarray(np_img)

    # --- Stage 9: Soft vignette ---
    vignette = Image.new('L', pil_img.size, 255)
    from PIL import ImageDraw
    draw = ImageDraw.Draw(vignette)
    for i in range(40):
        alpha = int(255 * (1 - i / 40.0))
        margin = i * 2
        draw.rectangle(
            [margin, margin, w - margin, h - margin],
            outline=alpha
        )
    vignette = vignette.filter(ImageFilter.GaussianBlur(radius=30))
    pil_img = Image.composite(pil_img, Image.new('RGB', pil_img.size, (40, 30, 50)), vignette)

    pil_img.save(output_path, 'JPEG', quality=90)
    file_size = os.path.getsize(output_path) / 1024
    print(f"  {os.path.basename(output_path)} ({file_size:.0f}KB)")


def main():
    base_dir = os.path.dirname(os.path.dirname(__file__))
    images_dir = os.path.join(base_dir, 'assets', 'images')
    originals_dir = os.path.join(images_dir, 'originals')

    photos = glob.glob(os.path.join(originals_dir, '*.jpg'))

    if not photos:
        print("No original photos found!")
        return

    print(f"Transforming {len(photos)} photos to watercolor style...\n")

    for photo_path in sorted(photos):
        name = os.path.basename(photo_path)
        output_path = os.path.join(images_dir, name)
        print(f"Processing {name}...")
        apply_watercolor(photo_path, output_path)

    print("\nDone! All photos transformed to watercolor style.")


if __name__ == '__main__':
    main()
