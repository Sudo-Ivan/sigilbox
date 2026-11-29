"""Render Sigilbox marks and the calculator and calendar disguise icons."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
BRAND = ROOT / "assets" / "brand"
ICON = ROOT / "assets" / "icon"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
FONT = ROOT / "assets" / "fonts" / "Inter-600.ttf"
FONT_REG = ROOT / "assets" / "fonts" / "Inter-400.ttf"

INK = (10, 10, 11, 255)
PAPER = (244, 244, 245, 255)
COPPER = (215, 161, 94, 255)
COPPER_DIM = (140, 112, 72, 255)
MIST = (161, 161, 170, 255)


def font(size: int, bold: bool = True) -> ImageFont.FreeTypeFont:
    path = FONT if bold else FONT_REG
    return ImageFont.truetype(str(path), size)


def draw_mark(
    canvas: Image.Image,
    cx: int,
    cy: int,
    scale: float,
    hole: tuple[int, int, int, int],
    key: tuple[int, int, int, int] = PAPER,
) -> None:
    draw = ImageDraw.Draw(canvas)

    def ring(radius: int, width: int, color: tuple[int, int, int, int]) -> None:
        if radius <= 0 or width <= 0:
            return
        mask = Image.new("L", canvas.size, 0)
        mask_draw = ImageDraw.Draw(mask)
        mask_draw.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=255)
        inner = radius - width
        if inner > 0:
            mask_draw.ellipse((cx - inner, cy - inner, cx + inner, cy + inner), fill=0)
        layer = Image.new("RGBA", canvas.size, color)
        layer.putalpha(mask)
        canvas.alpha_composite(layer)

    ring(int(292 * scale), max(2, int(28 * scale)), COPPER)
    ring(int(236 * scale), max(2, int(10 * scale)), COPPER_DIM)

    for angle_box in (
        (cx - int(8 * scale), cy - int(318 * scale), cx + int(8 * scale), cy - int(268 * scale)),
        (cx - int(8 * scale), cy + int(268 * scale), cx + int(8 * scale), cy + int(318 * scale)),
        (cx - int(318 * scale), cy - int(8 * scale), cx - int(268 * scale), cy + int(8 * scale)),
        (cx + int(268 * scale), cy - int(8 * scale), cx + int(318 * scale), cy + int(8 * scale)),
    ):
        draw.rounded_rectangle(angle_box, radius=int(6 * scale), fill=COPPER)

    head_r = int(62 * scale)
    head_y = cy - int(36 * scale)
    draw.ellipse(
        (cx - head_r, head_y - head_r, cx + head_r, head_y + head_r),
        fill=key,
    )
    inner = int(24 * scale)
    draw.ellipse(
        (cx - inner, head_y - inner, cx + inner, head_y + inner),
        fill=hole,
    )
    top = head_y + int(34 * scale)
    bottom = cy + int(168 * scale)
    half = int(30 * scale)
    flare = int(52 * scale)
    draw.polygon(
        [
            (cx - half, top),
            (cx + half, top),
            (cx + flare, bottom),
            (cx - flare, bottom),
        ],
        fill=key,
    )


def supersample(size: int, paint) -> Image.Image:
    big = paint(size * 8)
    return big.resize((size, size), Image.Resampling.LANCZOS)


def sigil_plate(size: int) -> Image.Image:
    def paint(dim: int) -> Image.Image:
        image = Image.new("RGBA", (dim, dim), INK)
        draw_mark(image, dim // 2, dim // 2, dim / 1024, INK)
        return image

    return supersample(size, paint)


def sigil_foreground(size: int) -> Image.Image:
    def paint(dim: int) -> Image.Image:
        image = Image.new("RGBA", (dim, dim), (0, 0, 0, 0))
        draw_mark(image, dim // 2, dim // 2, dim / 1024, (0, 0, 0, 0))
        return image

    return supersample(size, paint)


def wordmark(dark: bool) -> Image.Image:
    title = "Sigilbox"
    subtitle = "Offline authenticator"
    title_font = font(96)
    sub_font = font(30, bold=False)
    probe = ImageDraw.Draw(Image.new("RGBA", (8, 8)))
    title_box = probe.textbbox((0, 0), title, font=title_font)
    sub_box = probe.textbbox((0, 0), subtitle, font=sub_font)
    text_w = max(title_box[2] - title_box[0], sub_box[2] - sub_box[0])
    text_h = (title_box[3] - title_box[1]) + 12 + (sub_box[3] - sub_box[1])
    mark_size = 232
    gap = 12
    pad = 8
    key = PAPER if dark else INK

    def paint(dim: int) -> Image.Image:
        mark = Image.new("RGBA", (dim, dim), (0, 0, 0, 0))
        draw_mark(mark, dim // 2, dim // 2, dim / 1024, (0, 0, 0, 0), key)
        return mark

    mark = supersample(mark_size, paint)
    bounds = mark.getbbox()
    if bounds is not None:
        mark = mark.crop(bounds)
    width = pad * 2 + mark.width + gap + text_w
    height = pad * 2 + max(mark.height, text_h)
    image = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    mark_y = (height - mark.height) // 2
    image.alpha_composite(mark, (pad, mark_y))
    draw = ImageDraw.Draw(image)
    x = pad + mark.width + gap - title_box[0]
    y = (height - text_h) // 2 - title_box[1]
    title_color = PAPER if dark else INK
    sub_color = (196, 196, 204, 255) if dark else (90, 90, 98, 255)
    draw.text((x, y), title, font=title_font, fill=title_color)
    draw.text((x, y + (title_box[3] - title_box[1]) + 12), subtitle, font=sub_font, fill=sub_color)
    return image


def calculator_icon(size: int) -> Image.Image:
    image = Image.new("RGBA", (size, size), (232, 234, 237, 255))
    draw = ImageDraw.Draw(image)
    pad = int(size * 0.12)
    body = (pad, pad, size - pad, size - pad)
    draw.rounded_rectangle(body, radius=int(size * 0.08), fill=(44, 47, 51, 255))
    display = (
        int(size * 0.22),
        int(size * 0.20),
        int(size * 0.78),
        int(size * 0.34),
    )
    draw.rounded_rectangle(display, radius=int(size * 0.03), fill=(24, 26, 28, 255))
    gap = int(size * 0.022)
    left = int(size * 0.22)
    top = int(size * 0.40)
    cell = int(size * 0.095)
    colors = [
        (90, 96, 104, 255),
        (90, 96, 104, 255),
        (90, 96, 104, 255),
        (91, 141, 239, 255),
    ]
    for row in range(4):
        for col in range(4):
            x = left + col * (cell + gap)
            y = top + row * (cell + gap)
            fill = colors[col] if row == 3 else (232, 234, 237, 255)
            if row < 3 and col == 3:
                fill = (91, 141, 239, 255)
            draw.rounded_rectangle((x, y, x + cell, y + cell), radius=int(size * 0.02), fill=fill)
    return image


def calendar_icon(size: int) -> Image.Image:
    image = Image.new("RGBA", (size, size), (244, 241, 234, 255))
    draw = ImageDraw.Draw(image)
    card = (int(size * 0.14), int(size * 0.12), int(size * 0.86), int(size * 0.88))
    draw.rounded_rectangle(card, radius=int(size * 0.06), fill=(255, 255, 255, 255))
    header = (card[0], card[1], card[2], int(size * 0.36))
    draw.rounded_rectangle(header, radius=int(size * 0.06), fill=(49, 65, 85, 255))
    draw.rectangle(
        (card[0], int(size * 0.28), card[2], int(size * 0.36)),
        fill=(49, 65, 85, 255),
    )
    ring_y0 = int(size * 0.08)
    ring_y1 = int(size * 0.20)
    for cx in (int(size * 0.36), int(size * 0.64)):
        draw.rounded_rectangle(
            (cx - int(size * 0.03), ring_y0, cx + int(size * 0.03), ring_y1),
            radius=int(size * 0.02),
            fill=(49, 65, 85, 255),
        )
    num = "28"
    face = font(int(size * 0.28))
    box = draw.textbbox((0, 0), num, font=face)
    tw = box[2] - box[0]
    draw.text(
        ((size - tw) / 2, int(size * 0.46)),
        num,
        font=face,
        fill=(32, 36, 42, 255),
    )
    return image


def save_mipmaps(name: str, plate) -> None:
    sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    master = plate(1024)
    for folder, dim in sizes.items():
        path = RES / folder
        path.mkdir(parents=True, exist_ok=True)
        master.resize((dim, dim), Image.Resampling.LANCZOS).save(path / f"{name}.png")


def save_foregrounds() -> None:
    sizes = {
        "drawable-mdpi": 108,
        "drawable-hdpi": 162,
        "drawable-xhdpi": 216,
        "drawable-xxhdpi": 324,
        "drawable-xxxhdpi": 432,
    }
    calc = calculator_icon(1024)
    cal = calendar_icon(1024)
    for folder, dim in sizes.items():
        path = RES / folder
        path.mkdir(parents=True, exist_ok=True)
        calc.resize((dim, dim), Image.Resampling.LANCZOS).save(path / "ic_launcher_calc_fg.png")
        cal.resize((dim, dim), Image.Resampling.LANCZOS).save(path / "ic_launcher_cal_fg.png")


def main() -> None:
    BRAND.mkdir(parents=True, exist_ok=True)
    ICON.mkdir(parents=True, exist_ok=True)
    plate = sigil_plate(1024)
    foreground = sigil_foreground(1024)
    plate.save(ICON / "icon-1024.png")
    foreground.save(ICON / "fg-1024.png")
    plate.resize((512, 512), Image.Resampling.LANCZOS).save(BRAND / "mark.png")
    wordmark(dark=False).save(BRAND / "wordmark-light.png")
    wordmark(dark=True).save(BRAND / "wordmark-dark.png")
    calculator_icon(1024).save(ICON / "calc-1024.png")
    calendar_icon(1024).save(ICON / "cal-1024.png")
    save_mipmaps("ic_launcher_calc", calculator_icon)
    save_mipmaps("ic_launcher_cal", calendar_icon)
    save_foregrounds()
    web = ROOT / "web"
    icons = web / "icons"
    icons.mkdir(parents=True, exist_ok=True)
    plate.resize((32, 32), Image.Resampling.LANCZOS).save(web / "favicon.png")
    for dim, name in ((192, "Icon-192.png"), (512, "Icon-512.png")):
        plate.resize((dim, dim), Image.Resampling.LANCZOS).save(icons / name)
    for dim, name in ((192, "Icon-maskable-192.png"), (512, "Icon-maskable-512.png")):
        canvas = Image.new("RGBA", (dim, dim), INK)
        inset = plate.resize((int(dim * 0.72), int(dim * 0.72)), Image.Resampling.LANCZOS)
        canvas.alpha_composite(inset, ((dim - inset.width) // 2, (dim - inset.height) // 2))
        canvas.save(icons / name)


if __name__ == "__main__":
    main()
