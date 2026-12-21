//! Layout decisions independent of the GPU, also exercised by rustc --test.
use std::path::PathBuf;

pub(crate) fn steps(mut path: Vec<(String, PathBuf)>, width: f32, buttons: bool) -> Vec<(String, PathBuf)> {
    // Prefer the current name. Keep the collapsed parent reachable in the same place.
    let room = width - if buttons { 88. } else { 32. };
    let estimate = |s: &str| 21. + s.chars().map(|c| if c.is_ascii() { 7. } else { 13. }).sum::<f32>();
    if path.len() < 2 || path.iter().map(|(s, _)| estimate(s)).sum::<f32>() <= room {
        return path;
    }
    let mut start = path.len() - 1;
    let mut used = estimate(&path[start].0) + 34.;
    while start > 1 && used + estimate(&path[start - 1].0) <= room {
        start -= 1;
        used += estimate(&path[start].0);
    }
    path.drain(0..start - 1);
    path[0].0 = "…".into();
    path
}

// Don't turn an eight-pixel sliver into a meaningless dot. Keep the slot
// so adjacent fields and horizontal scrolling retain their geometry.
pub(crate) fn fragment(width: f32, cut: f32) -> bool {
    cut < width && cut > 0. && cut < 60.
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn window_and_split() {
        let path: Vec<_> = ["D:", "Temp", "CyberDeck-sample-folder", "RustStudio", "Downloads", "Project files"]
            .into_iter().map(|s| (s.to_string(), PathBuf::from(s))).collect();
        assert_eq!(steps(path.clone(), 920., false), path);
        for width in [210., 368., 518.] {
            let compact = steps(path.clone(), width, true);
            assert_eq!(compact.last(), path.last());
            assert_eq!(compact[0].0, "…");
            assert_eq!(compact[0].1, path[path.len() - compact.len()].1);
        }
        assert!(steps(vec![], 0., true).is_empty());
        assert_eq!(steps(path[..1].to_vec(), 0., false), path[..1]);
    }

    #[test]
    fn full_columns_are_not_hidden() {
        assert!(fragment(120., 14.));
        assert!(!fragment(40., 40.));
        assert!(!fragment(120., 60.));
    }
}
