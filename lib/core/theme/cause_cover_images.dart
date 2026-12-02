import '../models/shared/cause.dart';

/// Imagens de capa distintas e coerentes com cada causa social apoiada,
/// garantindo sentido visual nos cards de listagem conforme exigido em SI700.
String defaultCoverImageForCause(Cause cause) {
  return switch (cause) {
    Cause.animals => 'https://images.unsplash.com/photo-1548199973-03cce0bbc87b?auto=format&fit=crop&w=900&q=80',
    Cause.hunger => 'https://images.unsplash.com/photo-1593113598332-cd288d649433?auto=format&fit=crop&w=900&q=80',
    Cause.homelessness => 'https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?auto=format&fit=crop&w=900&q=80',
    Cause.children => 'https://images.unsplash.com/photo-1503454537195-1dcabb73ffb9?auto=format&fit=crop&w=900&q=80',
    Cause.education => 'https://images.unsplash.com/photo-1509062522246-3755977927d7?auto=format&fit=crop&w=900&q=80',
    Cause.health => 'https://images.unsplash.com/photo-1584515933487-779824d29309?auto=format&fit=crop&w=900&q=80',
  };
}
