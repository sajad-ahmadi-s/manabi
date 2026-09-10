// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'dashboard_summary.dart';

class DashboardSummaryMapper extends ClassMapperBase<DashboardSummary> {
  DashboardSummaryMapper._();

  static DashboardSummaryMapper? _instance;
  static DashboardSummaryMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DashboardSummaryMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'DashboardSummary';

  static int _$examCount(DashboardSummary v) => v.examCount;
  static const Field<DashboardSummary, int> _f$examCount = Field(
    'examCount',
    _$examCount,
  );
  static int _$participantCount(DashboardSummary v) => v.participantCount;
  static const Field<DashboardSummary, int> _f$participantCount = Field(
    'participantCount',
    _$participantCount,
  );
  static int _$storageUsedPercent(DashboardSummary v) => v.storageUsedPercent;
  static const Field<DashboardSummary, int> _f$storageUsedPercent = Field(
    'storageUsedPercent',
    _$storageUsedPercent,
  );

  @override
  final MappableFields<DashboardSummary> fields = const {
    #examCount: _f$examCount,
    #participantCount: _f$participantCount,
    #storageUsedPercent: _f$storageUsedPercent,
  };

  static DashboardSummary _instantiate(DecodingData data) {
    return DashboardSummary(
      examCount: data.dec(_f$examCount),
      participantCount: data.dec(_f$participantCount),
      storageUsedPercent: data.dec(_f$storageUsedPercent),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DashboardSummary fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DashboardSummary>(map);
  }

  static DashboardSummary fromJson(String json) {
    return ensureInitialized().decodeJson<DashboardSummary>(json);
  }
}

mixin DashboardSummaryMappable {
  String toJson() {
    return DashboardSummaryMapper.ensureInitialized()
        .encodeJson<DashboardSummary>(this as DashboardSummary);
  }

  Map<String, dynamic> toMap() {
    return DashboardSummaryMapper.ensureInitialized()
        .encodeMap<DashboardSummary>(this as DashboardSummary);
  }

  DashboardSummaryCopyWith<DashboardSummary, DashboardSummary, DashboardSummary>
  get copyWith =>
      _DashboardSummaryCopyWithImpl<DashboardSummary, DashboardSummary>(
        this as DashboardSummary,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DashboardSummaryMapper.ensureInitialized().stringifyValue(
      this as DashboardSummary,
    );
  }

  @override
  bool operator ==(Object other) {
    return DashboardSummaryMapper.ensureInitialized().equalsValue(
      this as DashboardSummary,
      other,
    );
  }

  @override
  int get hashCode {
    return DashboardSummaryMapper.ensureInitialized().hashValue(
      this as DashboardSummary,
    );
  }
}

extension DashboardSummaryValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DashboardSummary, $Out> {
  DashboardSummaryCopyWith<$R, DashboardSummary, $Out>
  get $asDashboardSummary =>
      $base.as((v, t, t2) => _DashboardSummaryCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DashboardSummaryCopyWith<$R, $In extends DashboardSummary, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? examCount, int? participantCount, int? storageUsedPercent});
  DashboardSummaryCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _DashboardSummaryCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DashboardSummary, $Out>
    implements DashboardSummaryCopyWith<$R, DashboardSummary, $Out> {
  _DashboardSummaryCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DashboardSummary> $mapper =
      DashboardSummaryMapper.ensureInitialized();
  @override
  $R call({int? examCount, int? participantCount, int? storageUsedPercent}) =>
      $apply(
        FieldCopyWithData({
          if (examCount != null) #examCount: examCount,
          if (participantCount != null) #participantCount: participantCount,
          if (storageUsedPercent != null)
            #storageUsedPercent: storageUsedPercent,
        }),
      );
  @override
  DashboardSummary $make(CopyWithData data) => DashboardSummary(
    examCount: data.get(#examCount, or: $value.examCount),
    participantCount: data.get(#participantCount, or: $value.participantCount),
    storageUsedPercent: data.get(
      #storageUsedPercent,
      or: $value.storageUsedPercent,
    ),
  );

  @override
  DashboardSummaryCopyWith<$R2, DashboardSummary, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DashboardSummaryCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

