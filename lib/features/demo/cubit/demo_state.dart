part of 'demo_cubit.dart';

enum DemoStatus { initial, loading, success, error }

@MappableClass(generateMethods: GenerateMethods.copy | GenerateMethods.equals)
final class DemoState with DemoStateMappable {
  const DemoState({
    this.status = DemoStatus.initial,
    this.role,
    this.generation = 0,
  });
  final DemoStatus status;
  final AccountRole? role;
  final int generation;
  bool get active => role != null;
  bool get busy => status == DemoStatus.loading;
}
