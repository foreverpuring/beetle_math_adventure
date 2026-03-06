#!/usr/bin/env python3
import cv2
import numpy as np
from PIL import Image, ImageEnhance, ImageFilter, ImageDraw
import os, glob


def apply_storybook(input_path, output_path):
    img = cv2.imread(input_path)
    if img is None:
        return
    h, w = img.shape[:2]

    smooth = img.copy()
    for _ in range(15):
        smooth = cv2.bilateralFilter(smooth, 9, 100, 100)

    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    gray = cv2.medianBlur(gray, 7)
    edges = cv2.adaptiveThreshold(
        gray, 255, cv2.ADAPTIVE_THRESH_MEAN_C, cv2.THRESH_BINARY, 9, 2
    )
    edges = cv2.dilate(
        cv2.bitwise_not(edges),
        np.ones((2, 2), np.uint8),
        iterations=1
    )
    edges = cv2.bitwise_not(edges)

    data = smooth.reshape((-1, 3)).astype(np.float32)
    criteria = (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 20, 1.0)
    K = 10
    _, labels, centers = cv2.kmeans(
        data, K, None, criteria, 10, cv2.KMEANS_PP_CENTERS
    )
    centers = np.uint8(centers)
    quantized = centers[labels.flatten()].reshape(smooth.shape)

    edges_3ch = cv2.cvtColor(edges, cv2.COLOR_GRAY2BGR)
    cartoon = cv2.bitwise_and(quantized, edges_3ch)

    blended = cv2.addWeighted(cartoon, 0.7, smooth, 0.3, 0)

    hsv = cv2.cvtColor(blended, cv2.COLOR_BGR2HSV).astype(np.float32)
    hsv[:, :, 1] = np.clip(hsv[:, :, 1] * 1.5, 0, 255)
    hsv[:, :, 2] = np.clip(hsv[:, :, 2] * 1.1, 0, 255)
    blended = cv2.cvtColor(hsv.astype(np.uint8), cv2.COLOR_HSV2BGR)

    pastel_shift = np.full_like(blended, (240, 230, 255), dtype=np.uint8)
    blended = cv2.addWeighted(blended, 0.82, pastel_shift, 0.18, 0)

    pil_img = Image.fromarray(cv2.cvtColor(blended, cv2.COLOR_BGR2RGB))

    pil_img = pil_img.filter(ImageFilter.SMOOTH)
    pil_img = ImageEnhance.Brightness(pil_img).enhance(1.05)

    warm = Image.new('RGB', pil_img.size, (255, 248, 235))
    pil_img = Image.blend(pil_img, warm, 0.10)

    np_img = np.array(pil_img).astype(np.float32)
    noise = np.random.normal(0, 4, np_img.shape).astype(np.float32)
    np_img = np.clip(np_img + noise, 0, 255).astype(np.uint8)
    pil_img = Image.fromarray(np_img)

    mask = Image.new('L', pil_img.size, 255)
    draw = ImageDraw.Draw(mask)
    border = 15
    for i in range(border):
        alpha = int(255 * (i / border))
        draw.rectangle([i, i, w - i - 1, h - i - 1], outline=alpha)
    mask = mask.filter(ImageFilter.GaussianBlur(radius=8))
    bg = Image.new('RGB', pil_img.size, (255, 250, 240))
    pil_img = Image.composite(pil_img, bg, mask)

    pil_img.save(output_path, 'JPEG', quality=92)
    return os.path.getsize(output_path)


def main():
    base = os.path.dirname(os.path.dirname(__file__))
    src_dir = os.path.join(base, "assets", "images", "originals")
    out_dir = os.path.join(base, "assets", "images")

    photos = sorted(glob.glob(os.path.join(src_dir, "*.jpg")))
    print(f"Transforming {len(photos)} photos to storybook illustration style...\n")

    for p in photos:
        name = os.path.basename(p)
        out = os.path.join(out_dir, name)
        print(f"  {name}...", end=" ", flush=True)
        size = apply_storybook(p, out)
        print(f"{size/1024:.0f}KB")

    print("\nDone!")


if __name__ == "__main__":
    main()
