//! # app
//!
//! Skeleton crate shipped with the template. Rename the package and this
//! directory for the project, or delete the crate and add your own.

/// Adds `left` and `right`.
pub fn add(left: i64, right: i64) -> i64 {
    left + right
}

#[cfg(test)]
mod tests {
    use super::add;

    #[test]
    fn adds_two_numbers() {
        assert_eq!(add(2, 2), 4, "two plus two");
    }
}
