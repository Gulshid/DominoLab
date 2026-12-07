import '../../playground/domain/entities/scene.dart';
abstract class SceneRepository {
 Future<Scene> save(Scene scene,String name,{String? existingId});
 Future<List<Scene>> list();
 Future<void> delete(String id);
}
