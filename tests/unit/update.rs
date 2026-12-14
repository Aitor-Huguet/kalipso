//! Unit tests for `src/update.rs`. Compiled as its `tests` module through the `#[path]` there, so
//! they reach private items.

use super::*;

#[test]
fn only_a_higher_plain_version_is_newer() {
    assert!(newer("v0.6.0", "0.5.0"));
    assert!(newer("v0.5.10", "0.5.9"), "numbers, not text");
    assert!(newer("v1.0.0", "0.99.99"));
    assert!(!newer("v0.5.0", "0.5.0"));
    assert!(!newer("v0.4.9", "0.5.0"));
    assert!(!newer("v0.6.0-rc1", "0.5.0"), "pre-releases aren't offered");
    assert!(!newer("releases", "0.5.0"), "no release yet");
    assert!(!newer("", "0.5.0"));
}

#[test]
fn an_answer_in_one_tab_stands_for_the_others() {
    let config = crate::test_support::dir("update-answer").join("config.json");
    let before = SystemTime::now() - Duration::from_secs(1);
    assert!(!answered(&config, "v9.0.0", before), "nothing answered yet");
    answer(&config, "v9.0.0");
    assert!(answered(&config, "v9.0.0", before));
    assert!(
        answered(&config, "v9.0.0", answers_since()),
        "a no lasts the hour"
    );
    assert!(
        !answered(&config, "v9.1.0", before),
        "a newer release asks again"
    );
    let after = SystemTime::now() + Duration::from_secs(1);
    assert!(
        !answered(&config, "v9.0.0", after),
        "asking again later isn't answered"
    );
}
