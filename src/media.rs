//! Pictures in the editor: image files, and the preview of an SVG.

use std::path::Path;
use std::sync::OnceLock;

use image::imageops::FilterType;
use image::{DynamicImage, ImageReader, RgbaImage};
use ratatui::Frame;
use ratatui::layout::{Rect, Size};
use ratatui::style::Style;
use ratatui::widgets::Paragraph;
use ratatui_image::picker::Picker;
use ratatui_image::protocol::StatefulProtocol;
use ratatui_image::{CropOptions, FontSize, Resize, StatefulImage};

use crate::theme;

/// The files opened as pictures rather than text.
pub const EXTENSIONS: [&str; 7] = ["png", "jpg", "jpeg", "gif", "webp", "bmp", "ico"];

static PICKER: OnceLock<Picker> = OnceLock::new();

/// Asks the terminal how it draws pictures: real pixels in WezTerm, kitty, iTerm2 and sixel
/// terminals, half blocks elsewhere. Must run before anything else reads stdin, which would take
/// the answer.
pub fn init() {
    let _ = PICKER.set(Picker::from_query_stdio().unwrap_or_else(|_| Picker::halfblocks()));
}

fn picker() -> &'static Picker {
    PICKER.get_or_init(Picker::halfblocks)
}

/// A cell's size in pixels, as the terminal says now. The answer asked for at startup can come
/// before the window has its font (WezTerm said 8×16 for 9×24), and a font size change makes it
/// stale.
pub fn cell_size() -> (u16, u16) {
    let asked = picker().font_size();
    if cfg!(test) {
        return (asked.width, asked.height);
    }
    // SAFETY: TIOCGWINSZ writes a winsize, which all zeros is a valid value of.
    let mut size: libc::winsize = unsafe { std::mem::zeroed() };
    let ok = unsafe { libc::ioctl(libc::STDOUT_FILENO, libc::TIOCGWINSZ, &mut size) } == 0;
    if ok && size.ws_col > 0 && size.ws_row > 0 && size.ws_xpixel >= size.ws_col {
        return (size.ws_xpixel / size.ws_col, size.ws_ypixel / size.ws_row);
    }
    (asked.width, asked.height)
}

pub fn is_image(path: &Path) -> bool {
    path.extension()
        .and_then(|e| e.to_str())
        .is_some_and(|e| EXTENSIONS.contains(&e.to_ascii_lowercase().as_str()))
}

/// A picture ready to draw, and the line under it.
pub struct Shown {
    protocol: StatefulProtocol,
    pub caption: String,
}

impl Shown {
    pub fn new(image: DynamicImage, caption: String) -> Shown {
        // How the terminal draws pictures, from the picker, with the cell size it has now.
        let kind =
            (picker().new_resize_protocol(DynamicImage::new_rgba8(1, 1))).protocol_type_owned();
        let (width, height) = cell_size();
        let cell = FontSize::new(width, height);
        Shown {
            protocol: StatefulProtocol::new(image, cell, None, kind),
            caption,
        }
    }
}

/// Decodes an image file. A GIF shows its first frame.
// ponytail: decodes on the UI thread; move it to a thread if big photos stall the editor.
pub fn load(path: &Path, max_bytes: u64) -> Result<Shown, String> {
    let (image, caption) = decode(path, max_bytes)?;
    Ok(Shown::new(image, caption))
}

/// The size of a file small enough to read. A pipe or a device would never end.
fn size_of(path: &Path, max_bytes: u64) -> Result<u64, String> {
    let meta = std::fs::metadata(path).map_err(|e| e.to_string())?;
    if !meta.is_file() {
        return Err("not a file".into());
    }
    if meta.len() > max_bytes {
        return Err(format!(
            "too large to show ({} MB)",
            meta.len() / (1024 * 1024)
        ));
    }
    Ok(meta.len())
}

/// An image file's picture, and a line saying what it is.
fn decode(path: &Path, max_bytes: u64) -> Result<(DynamicImage, String), String> {
    let size = size_of(path, max_bytes)?;
    let reader = ImageReader::open(path)
        .and_then(ImageReader::with_guessed_format)
        .map_err(|e| e.to_string())?;
    let format = reader.format().map(|f| format!("{f:?}").to_uppercase());
    let image = reader.decode().map_err(|e| e.to_string())?;
    let caption = format!(
        "{} × {} · {} · {}",
        image.width(),
        image.height(),
        format.unwrap_or_else(|| "image".into()),
        human_size(size)
    );
    Ok((image, caption))
}

/// A picture in a Markdown page: `width` pixels wide or as wide as it is, but no wider than
/// `room` cells, scaled to its place once. With the cells it fills.
pub fn figure(
    path: &Path,
    width: Option<u32>,
    room: u16,
    max_bytes: u64,
) -> Result<(Shown, Size), String> {
    let image = if path
        .extension()
        .is_some_and(|e| e.eq_ignore_ascii_case("svg"))
    {
        size_of(path, max_bytes)?;
        let tree = parse_svg(&std::fs::read_to_string(path).map_err(|e| e.to_string())?)?;
        rasterize(&tree, width.map_or(1.0, |w| w as f32 / tree.size().width()))?
    } else {
        decode(path, max_bytes)?.0
    };
    let (cell_width, cell_height) = cell_size();
    let (cell_width, cell_height) = (u32::from(cell_width.max(1)), u32::from(cell_height.max(1)));
    let wide = (width.unwrap_or(image.width())).min(u32::from(room) * cell_width);
    let image = image.resize(wide.max(1), u32::MAX, FilterType::Triangle);
    let cells = Size::new(
        image.width().div_ceil(cell_width) as u16,
        image.height().div_ceil(cell_height) as u16,
    );
    Ok((Shown::new(image, String::new()), cells))
}

fn parse_svg(text: &str) -> Result<resvg::usvg::Tree, String> {
    static FONTS: OnceLock<resvg::usvg::FontdbResolver> = OnceLock::new();
    let resolvers = resvg::usvg::Resolvers {
        font: FONTS.get_or_init(resvg::usvg::FontdbResolver::system),
        ..Default::default()
    };
    resvg::usvg::Tree::from_str(text, &resvg::usvg::Options::default(), &resolvers)
        .map_err(|e| e.to_string())
}

/// An SVG drawn `scale` times its own size, transparent where it is.
fn rasterize(tree: &resvg::usvg::Tree, scale: f32) -> Result<DynamicImage, String> {
    let size = tree.size();
    let (width, height) = (
        (size.width() * scale).ceil() as u32,
        (size.height() * scale).ceil() as u32,
    );
    let mut pixmap =
        resvg::tiny_skia::Pixmap::new(width, height).ok_or("the SVG has no size".to_owned())?;
    resvg::render(
        tree,
        resvg::tiny_skia::Transform::from_scale(scale, scale),
        &mut pixmap.as_mut(),
    );
    let image = RgbaImage::from_raw(width, height, pixmap.take_demultiplied())
        .ok_or("the SVG didn't draw".to_owned())?;
    Ok(DynamicImage::ImageRgba8(image))
}

/// Draws an SVG document's text to fit `area` (in cells) as sharply as the terminal shows it,
/// transparent where it is.
pub fn svg(text: &str, area: Size) -> Result<Shown, String> {
    let tree = parse_svg(text)?;
    let size = tree.size();
    let cell = cell_size();
    let room = (
        f32::from(area.width.max(1)) * f32::from(cell.0),
        f32::from(area.height.saturating_sub(1).max(1)) * f32::from(cell.1),
    );
    let scale = (room.0 / size.width()).min(room.1 / size.height());
    let image = rasterize(&tree, scale)?;
    let caption = format!("{} × {} · SVG", size.width().round(), size.height().round());
    Ok(Shown::new(image, caption))
}

fn human_size(bytes: u64) -> String {
    match bytes {
        0..1_000 => format!("{bytes} B"),
        1_000..1_000_000 => format!("{} kB", bytes / 1_000),
        _ => format!("{:.1} MB", bytes as f64 / 1e6),
    }
}

/// The picture fitted and centered in `area`, with its caption on the last row.
pub fn draw(frame: &mut Frame, area: Rect, shown: &mut Shown) {
    if area.height < 2 {
        return;
    }
    let room = Rect {
        height: area.height - 1,
        ..area
    };
    let fits = shown
        .protocol
        .size_for(Resize::Fit(None), Size::new(room.width, room.height));
    let at = Rect {
        x: room.x + (room.width.saturating_sub(fits.width)) / 2,
        y: room.y + (room.height.saturating_sub(fits.height)) / 2,
        width: fits.width.min(room.width),
        height: fits.height.min(room.height),
    };
    frame.render_stateful_widget(StatefulImage::default(), at, &mut shown.protocol);
    let caption = Paragraph::new(shown.caption.as_str())
        .style(Style::new().fg(theme::MUTED))
        .centered();
    frame.render_widget(caption, Rect::new(area.x, area.bottom() - 1, area.width, 1));
}

/// The rows of a figure that are in `area`: its bottom when its top is scrolled away.
pub fn draw_rows(frame: &mut Frame, area: Rect, shown: &mut Shown, clip_top: bool) {
    let options = CropOptions {
        clip_top,
        clip_left: false,
    };
    let image = StatefulImage::default().resize(Resize::Crop(Some(options)));
    frame.render_stateful_widget(image, area, &mut shown.protocol);
}

#[cfg(test)]
#[path = "../tests/unit/media.rs"]
mod tests;
