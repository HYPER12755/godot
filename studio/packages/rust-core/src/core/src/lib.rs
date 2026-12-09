pub fn clamp01(value: f32) -> f32 {
    value.clamp(0.0, 1.0)
}

pub fn lerp(a: f32, b: f32, t: f32) -> f32 {
    a + (b - a) * clamp01(t)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn clamp_and_lerp() {
        assert_eq!(clamp01(2.0), 1.0);
        assert_eq!(lerp(0.0, 10.0, 0.5), 5.0);
    }
}
