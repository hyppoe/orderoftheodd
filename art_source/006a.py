from into_the_odd import image, path

def main():
    image("odd_star", 48, 48, [
        path("M24 4L30 17L44 19L33 29L34 43L22 36L9 42L12 27L3 18L17 16Z", "#e7ba71", "#49352d", 3),
        path("M15 20L22 17L24 11 M27 32L31 37", "none", "#f4deb6", 2)
    ])
    image("odd_scrap", 48, 48, [
        path("M4 24L17 9L24 14L36 7L43 18L38 26L43 31L29 43L21 37L13 41Z", "#a78061", "#49352d", 3),
        path("M13 25L20 23L22 19L31 21L35 17 M26 34L33 29", "none", "#e5c38e", 2)
    ])

if __name__ == "__main__":
    main()
