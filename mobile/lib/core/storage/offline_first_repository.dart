abstract interface class OfflineFirstRepository<Entity, Identifier> {
  Future<Entity?> getLocal(Identifier id);

  Stream<List<Entity>> watchLocal();

  Future<void> saveLocal(Entity entity);

  Future<void> queueCreate(Entity entity);

  Future<void> queueDelete(Identifier id);

  Future<void> queueUpdate(Entity entity);
}
