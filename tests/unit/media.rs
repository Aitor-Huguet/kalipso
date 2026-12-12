//! Unit tests for `src/media.rs`.

use super::*;

#[test]
fn an_svg_is_drawn_in_its_own_shape() {
    let shown = svg(r#"<svg xmlns="http://www.w3.org/2000/svg" width="200" height="100"><rect width="200" height="100" fill="red"/></svg>"#, Size::new(100, 101)).unwrap();
    assert_eq!(shown.caption, "200 × 100 · SVG");
    // Twice as wide as tall, in cells twice as tall as wide (the half-block picker's).
    let fits = shown
        .protocol
        .size_for(Resize::Fit(None), Size::new(100, 100));
    assert_eq!((fits.width, fits.height), (100, 25));
    assert!(svg("<svg", Size::new(10, 10)).is_err());
}

#[test]
fn a_figure_is_as_wide_as_asked_or_as_it_is_but_fits_its_room() {
    let dir = std::env::temp_dir().join(format!("kalipso-figure-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let png = dir.join("wide.png");
    RgbaImage::new(400, 100).save(&png).unwrap();
    let svg = dir.join("logo.svg");
    std::fs::write(
        &svg,
        r#"<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"/>"#,
    )
    .unwrap();
    // The half-block picker's cells are 10 × 20 pixels.
    let cells = |path: &Path, width, room| figure(path, width, room, 1 << 20).unwrap().1;
    assert_eq!(cells(&png, None, 100), Size::new(40, 5));
    assert_eq!(cells(&png, None, 20), Size::new(20, 3));
    assert_eq!(cells(&png, Some(200), 100), Size::new(20, 3));
    assert_eq!(cells(&svg, Some(80), 100), Size::new(8, 4));
    assert!(
        figure(&dir, None, 10, 1 << 20).is_err(),
        "a folder isn't a picture"
    );
    std::fs::remove_dir_all(&dir).unwrap();
}
