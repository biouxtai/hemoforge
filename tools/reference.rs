// Reference-only behavioral fixture for the Blood math and lifecycle tests.
use bevy_ecs::world::World;
use bevy_math::{Mat4, Quat, Vec3};

fn main() {
    for _ in 0..6 {
        for size in [1000, 10000, 100000, 1000000] { timing(size) }
    }
    let mut world = World::new();
    let old = world.spawn_empty().id();
    world.despawn(old);
    let new = world.spawn_empty().id();
    assert_ne!(old, new);
    assert!(world.get_entity(old).is_err());
    assert_eq!(Vec3::X.cross(Vec3::Y), Vec3::Z);
    let m = Mat4::from_scale_rotation_translation(Vec3::splat(2.), Quat::IDENTITY, Vec3::X);
    assert_eq!(m.transform_point3(Vec3::X).x, 3.);
    assert_eq!(m.inverse().transform_point3(Vec3::X).x, 0.);
    let r = Quat::from_rotation_z(std::f32::consts::FRAC_PI_2);
    assert!((r * Vec3::X - Vec3::Y).length() < 1e-5);
    println!("stale rejected, X cross Y = Z, TRS x = 3, inverse x = 0, quarter turn = Y");
}

#[derive(bevy_ecs::component::Component)]
struct Item {
    a: Option<u64>,
    b: bool,
}

fn timing(n: usize) {
    use std::time::Instant;
    let mut w = World::new();
    let start = Instant::now();
    for i in 0..n {
        w.spawn(Item { a: None, b: i % 2 == 0 });
    }
    let spawn = start.elapsed();
    let mut q = w.query::<&mut Item>();
    let start = Instant::now();
    for mut item in q.iter_mut(&mut w) {
        item.a = Some(1);
    }
    let insert = start.elapsed();
    let start = Instant::now();
    let count = q.iter(&w).filter(|r| r.b && r.a.is_some()).count();
    let pair = start.elapsed();
    assert_eq!(count, n / 2);
    println!("{n} {} {} {}", spawn.as_nanos(), insert.as_nanos(), pair.as_nanos());
}
