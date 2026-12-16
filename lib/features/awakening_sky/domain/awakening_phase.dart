/// Ordered stages of the "Awakening Sky" scene.
///
/// Phases only ever move forward; presentation code may compare them with
/// [isAtLeast] to decide what is visible.
enum AwakeningPhase {
  /// Morning light slowly appears while clouds drift.
  dawn,

  /// The camera glides down towards the meadow.
  descending,

  /// Lila smiles, waves and speaks her greeting.
  greeting,

  /// The big flower appears and Lila invites the child to touch it.
  flowerPrompt,

  /// Lila has finished speaking; the flower keeps waiting for the child.
  flowerReady;

  bool isAtLeast(AwakeningPhase other) => index >= other.index;
}
