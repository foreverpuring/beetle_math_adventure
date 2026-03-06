#!/usr/bin/env python3
import cv2
import numpy as np
import os, glob


def apply_anime(input_path, output_path):
    img = cv2.imread(input_path)
    if img is None:
        return 0
    h, w = img.shape[:2]

    # --- 1. Extreme smoothing: remove ALL photographic texture ---
    smooth = img.copy()
    for _ in range(25):
        smooth = cv2.bilateralFilter(smooth, 9, 120, 120)

    # Additional edge-preserving filter for ultra-clean anime look
    smooth = cv2.edgePreservingFilter(smooth, flags=1, sigma_s=60, sigma_r=0.5)

    # --- 2. Color quantization: flat anime shading (8 colors) ---
    data = smooth.reshape((-1, 3)).astype(np.float32)
    criteria = (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 30, 0.5)
    _, labels, centers = cv2.kmeans(
        data, 8, None, criteria, 10, cv2.KMEANS_PP_CENTERS
    )
    centers = np.uint8(centers)
    flat = centers[labels.flatten()].reshape(smooth.shape)

    # --- 3. Blend flat colors with smooth for softer anime feel ---
    anime = cv2.addWeighted(flat, 0.6, smooth, 0.4, 0)

    # --- 4. Strong clean edge lines (anime outlines) ---
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    gray = cv2.GaussianBlur(gray, (5, 5), 0)

    # Adaptive threshold for clean lines
    edges = cv2.adaptiveThreshold(
        gray, 255, cv2.ADAPTIVE_THRESH_MEAN_C, cv2.THRESH_BINARY, 7, 3
    )

    # Thicken lines
    kernel = np.ones((2, 2), np.uint8)
    edges_inv = cv2.bitwise_not(edges)
    edges_inv = cv2.dilate(edges_inv, kernel, iterations=1)

    # Clean up noise in edges
    edges_inv = cv2.morphologyEx(edges_inv, cv2.MORPH_CLOSE, kernel)
    edges_clean = cv2.bitwise_not(edges_inv)

    # Apply edges
    edges_3ch = cv2.cvtColor(edges_clean, cv2.COLOR_GRAY2BGR)
    anime = cv2.bitwise_and(anime, edges_3ch)

    # --- 5. Boost saturation (anime = vivid colors) ---
    hsv = cv2.cvtColor(anime, cv2.COLOR_BGR2HSV).astype(np.float32)
    hsv[:, :, 1] = np.clip(hsv[:, :, 1] * 1.8, 0, 255)  # strong saturation
    hsv[:, :, 2] = np.clip(hsv[:, :, 2] * 1.15, 0, 255)  # slightly brighter
    anime = cv2.cvtColor(hsv.astype(np.uint8), cv2.COLOR_HSV2BGR)

    # --- 6. Anime sky enhancement (top portion gets bluer/cleaner) ---
    sky_h = h // 3
    sky_region = anime[:sky_h, :]
    sky_hsv = cv2.cvtColor(sky_region, cv2.COLOR_BGR2HSV).astype(np.float32)

    # Detect blue-ish sky pixels and enhance them
    blue_mask = (sky_hsv[:, :, 0] > 85) & (sky_hsv[:, :, 0] < 135)
    sky_hsv[blue_mask, 1] = np.clip(sky_hsv[blue_mask, 1] * 1.4, 0, 255)
    sky_hsv[blue_mask, 2] = np.clip(sky_hsv[blue_mask, 2] * 1.1, 0, 255)
    anime[:sky_h, :] = cv2.cvtColor(sky_hsv.astype(np.uint8), cv2.COLOR_HSV2BGR)

    # --- 7. Subtle anime bloom/glow on bright areas ---
    bright = cv2.GaussianBlur(anime, (0, 0), 10)
    anime = cv2.addWeighted(anime, 0.9, bright, 0.1, 0)

    # --- 8. Final clean-up: slight sharpen for crisp anime look ---
    sharpen_kernel = np.array([
        [0, -0.5, 0],
        [-0.5, 3, -0.5],
        [0, -0.5, 0]
    ])
    anime = cv2.filter2D(anime, -1, sharpen_kernel)
    anime = np.clip(anime, 0, 255).astype(np.uint8)

    cv2.imwrite(output_path, anime, [cv2.IMWRITE_JPEG_QUALITY, 92])
    return os.path.getsize(output_path)


def main():
    base = os.path.dirname(os.path.dirname(__file__))
    src_dir = os.path.join(base, "assets", "images", "originals")
    out_dir = os.path.join(base, "assets", "images")

    photos = sorted(glob.glob(os.path.join(src_dir, "*.jpg")))
    print(f"Transforming {len(photos)} photos to anime style...\n")

    for p in photos:
        name = os.path.basename(p)
        out = os.path.join(out_dir, name)
        print(f"  {name}...", end=" ", flush=True)
        size = apply_anime(p, out)
        print(f"{size/1024:.0f}KB")

    print("\nDone!")


if __name__ == "__main__":
    main()
