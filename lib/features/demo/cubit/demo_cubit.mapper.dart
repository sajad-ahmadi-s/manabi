// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'demo_cubit.dart';

class DemoStateMapper extends ClassMapperBase<DemoState> {
  DemoStateMapper._();

  static DemoStateMapper? _instance;
  static DemoStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DemoStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'DemoState';

  static DemoStatus _$status(DemoState v) => v.status;
  static const Field<DemoState, DemoStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: DemoStatus.initial,
  );
  static AccountRole? _$role(DemoState v) => v.role;
  static const Field<DemoState, AccountRole> _f$role = Field(
    'role',
    _$role,
    opt: true,
  );
  static int _$generation(DemoState v) => v.generation;
  static const Field<DemoState, int> _f$generation = Field(
    'generation',
    _$generation,
    opt: true,
    def: 0,
  );
  static bool _$active(DemoState v) => v.active;
  static const Field<DemoState, bool> _f$active = Field(
    'active',
    _$active,
    mode: FieldMode.member,
  );
  static bool _$busy(DemoState v) => v.busy;
  static const Field<DemoState, bool> _f$busy = Field(
    'busy',
    _$busy,
    mode: FieldMode.member,
  );

  @override
  final MappableFields<DemoState> fields = const {
    #status: _f$status,
    #role: _f$role,
    #generation: _f$generation,
    #active: _f$active,
    #busy: _f$busy,
  };

  static DemoState _instantiate(DecodingData data) {
    return DemoState(
      status: data.dec(_f$status),
      role: data.dec(_f$role),
      generation: data.dec(_f$generation),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin DemoStateMappable {
  DemoStateCopyWith<DemoState, DemoState, DemoState> get copyWith =>
      _DemoStateCopyWithImpl<DemoState, DemoState>(
        this as DemoState,
        $identity,
        $identity,
      );
  @override
  bool operator ==(Object other) {
    return DemoStateMapper.ensureInitialized().equalsValue(
      this as DemoState,
      other,
    );
  }

  @override
  int get hashCode {
    return DemoStateMapper.ensureInitialized().hashValue(this as DemoState);
  }
}

extension DemoStateValueCopy<$R, $Out> on ObjectCopyWith<$R, DemoState, $Out> {
  DemoStateCopyWith<$R, DemoState, $Out> get $asDemoState =>
      $base.as((v, t, t2) => _DemoStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DemoStateCopyWith<$R, $In extends DemoState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({DemoStatus? status, AccountRole? role, int? generation});
  DemoStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DemoStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DemoState, $Out>
    implements DemoStateCopyWith<$R, DemoState, $Out> {
  _DemoStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DemoState> $mapper =
      DemoStateMapper.ensureInitialized();
  @override
  $R call({DemoStatus? status, Object? role = $none, int? generation}) =>
      $apply(
        FieldCopyWithData({
          if (status != null) #status: status,
          if (role != $none) #role: role,
          if (generation != null) #generation: generation,
        }),
      );
  @override
  DemoState $make(CopyWithData data) => DemoState(
    status: data.get(#status, or: $value.status),
    role: data.get(#role, or: $value.role),
    generation: data.get(#generation, or: $value.generation),
  );

  @override
  DemoStateCopyWith<$R2, DemoState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DemoStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

