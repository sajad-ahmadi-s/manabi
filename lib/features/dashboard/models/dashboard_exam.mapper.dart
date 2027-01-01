// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'dashboard_exam.dart';

class DashboardExamMapper extends ClassMapperBase<DashboardExam> {
  DashboardExamMapper._();

  static DashboardExamMapper? _instance;
  static DashboardExamMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DashboardExamMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'DashboardExam';

  static String _$id(DashboardExam v) => v.id;
  static const Field<DashboardExam, String> _f$id = Field('id', _$id);
  static String _$ownerId(DashboardExam v) => v.ownerId;
  static const Field<DashboardExam, String> _f$ownerId = Field(
    'ownerId',
    _$ownerId,
  );
  static String _$title(DashboardExam v) => v.title;
  static const Field<DashboardExam, String> _f$title = Field('title', _$title);
  static DashboardExamStatus _$status(DashboardExam v) => v.status;
  static const Field<DashboardExam, DashboardExamStatus> _f$status = Field(
    'status',
    _$status,
  );
  static int _$participantCount(DashboardExam v) => v.participantCount;
  static const Field<DashboardExam, int> _f$participantCount = Field(
    'participantCount',
    _$participantCount,
  );
  static int _$questionCount(DashboardExam v) => v.questionCount;
  static const Field<DashboardExam, int> _f$questionCount = Field(
    'questionCount',
    _$questionCount,
  );
  static int _$durationMinutes(DashboardExam v) => v.durationMinutes;
  static const Field<DashboardExam, int> _f$durationMinutes = Field(
    'durationMinutes',
    _$durationMinutes,
  );
  static bool _$participantsKnown(DashboardExam v) => v.participantsKnown;
  static const Field<DashboardExam, bool> _f$participantsKnown = Field(
    'participantsKnown',
    _$participantsKnown,
    opt: true,
    def: true,
  );
  static StudentAttemptStatus? _$studentStatus(DashboardExam v) =>
      v.studentStatus;
  static const Field<DashboardExam, StudentAttemptStatus> _f$studentStatus =
      Field('studentStatus', _$studentStatus, opt: true);
  static bool? _$studentResultReleased(DashboardExam v) =>
      v.studentResultReleased;
  static const Field<DashboardExam, bool> _f$studentResultReleased = Field(
    'studentResultReleased',
    _$studentResultReleased,
    opt: true,
  );
  static bool _$isDescriptive(DashboardExam v) => v.isDescriptive;
  static const Field<DashboardExam, bool> _f$isDescriptive = Field(
    'isDescriptive',
    _$isDescriptive,
    opt: true,
    def: false,
  );
  static String? _$scheduleLabel(DashboardExam v) => v.scheduleLabel;
  static const Field<DashboardExam, String> _f$scheduleLabel = Field(
    'scheduleLabel',
    _$scheduleLabel,
    opt: true,
  );
  static DateTime? _$opensAt(DashboardExam v) => v.opensAt;
  static const Field<DashboardExam, DateTime> _f$opensAt = Field(
    'opensAt',
    _$opensAt,
    opt: true,
  );
  static DateTime? _$closesAt(DashboardExam v) => v.closesAt;
  static const Field<DashboardExam, DateTime> _f$closesAt = Field(
    'closesAt',
    _$closesAt,
    opt: true,
  );
  static String? _$bookletFileId(DashboardExam v) => v.bookletFileId;
  static const Field<DashboardExam, String> _f$bookletFileId = Field(
    'bookletFileId',
    _$bookletFileId,
    opt: true,
  );
  static String? _$publicCode(DashboardExam v) => v.publicCode;
  static const Field<DashboardExam, String> _f$publicCode = Field(
    'publicCode',
    _$publicCode,
    opt: true,
  );

  @override
  final MappableFields<DashboardExam> fields = const {
    #id: _f$id,
    #ownerId: _f$ownerId,
    #title: _f$title,
    #status: _f$status,
    #participantCount: _f$participantCount,
    #questionCount: _f$questionCount,
    #durationMinutes: _f$durationMinutes,
    #participantsKnown: _f$participantsKnown,
    #studentStatus: _f$studentStatus,
    #studentResultReleased: _f$studentResultReleased,
    #isDescriptive: _f$isDescriptive,
    #scheduleLabel: _f$scheduleLabel,
    #opensAt: _f$opensAt,
    #closesAt: _f$closesAt,
    #bookletFileId: _f$bookletFileId,
    #publicCode: _f$publicCode,
  };

  static DashboardExam _instantiate(DecodingData data) {
    return DashboardExam(
      id: data.dec(_f$id),
      ownerId: data.dec(_f$ownerId),
      title: data.dec(_f$title),
      status: data.dec(_f$status),
      participantCount: data.dec(_f$participantCount),
      questionCount: data.dec(_f$questionCount),
      durationMinutes: data.dec(_f$durationMinutes),
      participantsKnown: data.dec(_f$participantsKnown),
      studentStatus: data.dec(_f$studentStatus),
      studentResultReleased: data.dec(_f$studentResultReleased),
      isDescriptive: data.dec(_f$isDescriptive),
      scheduleLabel: data.dec(_f$scheduleLabel),
      opensAt: data.dec(_f$opensAt),
      closesAt: data.dec(_f$closesAt),
      bookletFileId: data.dec(_f$bookletFileId),
      publicCode: data.dec(_f$publicCode),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DashboardExam fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DashboardExam>(map);
  }

  static DashboardExam fromJson(String json) {
    return ensureInitialized().decodeJson<DashboardExam>(json);
  }
}

mixin DashboardExamMappable {
  String toJson() {
    return DashboardExamMapper.ensureInitialized().encodeJson<DashboardExam>(
      this as DashboardExam,
    );
  }

  Map<String, dynamic> toMap() {
    return DashboardExamMapper.ensureInitialized().encodeMap<DashboardExam>(
      this as DashboardExam,
    );
  }

  DashboardExamCopyWith<DashboardExam, DashboardExam, DashboardExam>
  get copyWith => _DashboardExamCopyWithImpl<DashboardExam, DashboardExam>(
    this as DashboardExam,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return DashboardExamMapper.ensureInitialized().stringifyValue(
      this as DashboardExam,
    );
  }

  @override
  bool operator ==(Object other) {
    return DashboardExamMapper.ensureInitialized().equalsValue(
      this as DashboardExam,
      other,
    );
  }

  @override
  int get hashCode {
    return DashboardExamMapper.ensureInitialized().hashValue(
      this as DashboardExam,
    );
  }
}

extension DashboardExamValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DashboardExam, $Out> {
  DashboardExamCopyWith<$R, DashboardExam, $Out> get $asDashboardExam =>
      $base.as((v, t, t2) => _DashboardExamCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DashboardExamCopyWith<$R, $In extends DashboardExam, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    String? ownerId,
    String? title,
    DashboardExamStatus? status,
    int? participantCount,
    int? questionCount,
    int? durationMinutes,
    bool? participantsKnown,
    StudentAttemptStatus? studentStatus,
    bool? studentResultReleased,
    bool? isDescriptive,
    String? scheduleLabel,
    DateTime? opensAt,
    DateTime? closesAt,
    String? bookletFileId,
    String? publicCode,
  });
  DashboardExamCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DashboardExamCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DashboardExam, $Out>
    implements DashboardExamCopyWith<$R, DashboardExam, $Out> {
  _DashboardExamCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DashboardExam> $mapper =
      DashboardExamMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    String? ownerId,
    String? title,
    DashboardExamStatus? status,
    int? participantCount,
    int? questionCount,
    int? durationMinutes,
    bool? participantsKnown,
    Object? studentStatus = $none,
    Object? studentResultReleased = $none,
    bool? isDescriptive,
    Object? scheduleLabel = $none,
    Object? opensAt = $none,
    Object? closesAt = $none,
    Object? bookletFileId = $none,
    Object? publicCode = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (ownerId != null) #ownerId: ownerId,
      if (title != null) #title: title,
      if (status != null) #status: status,
      if (participantCount != null) #participantCount: participantCount,
      if (questionCount != null) #questionCount: questionCount,
      if (durationMinutes != null) #durationMinutes: durationMinutes,
      if (participantsKnown != null) #participantsKnown: participantsKnown,
      if (studentStatus != $none) #studentStatus: studentStatus,
      if (studentResultReleased != $none)
        #studentResultReleased: studentResultReleased,
      if (isDescriptive != null) #isDescriptive: isDescriptive,
      if (scheduleLabel != $none) #scheduleLabel: scheduleLabel,
      if (opensAt != $none) #opensAt: opensAt,
      if (closesAt != $none) #closesAt: closesAt,
      if (bookletFileId != $none) #bookletFileId: bookletFileId,
      if (publicCode != $none) #publicCode: publicCode,
    }),
  );
  @override
  DashboardExam $make(CopyWithData data) => DashboardExam(
    id: data.get(#id, or: $value.id),
    ownerId: data.get(#ownerId, or: $value.ownerId),
    title: data.get(#title, or: $value.title),
    status: data.get(#status, or: $value.status),
    participantCount: data.get(#participantCount, or: $value.participantCount),
    questionCount: data.get(#questionCount, or: $value.questionCount),
    durationMinutes: data.get(#durationMinutes, or: $value.durationMinutes),
    participantsKnown: data.get(
      #participantsKnown,
      or: $value.participantsKnown,
    ),
    studentStatus: data.get(#studentStatus, or: $value.studentStatus),
    studentResultReleased: data.get(
      #studentResultReleased,
      or: $value.studentResultReleased,
    ),
    isDescriptive: data.get(#isDescriptive, or: $value.isDescriptive),
    scheduleLabel: data.get(#scheduleLabel, or: $value.scheduleLabel),
    opensAt: data.get(#opensAt, or: $value.opensAt),
    closesAt: data.get(#closesAt, or: $value.closesAt),
    bookletFileId: data.get(#bookletFileId, or: $value.bookletFileId),
    publicCode: data.get(#publicCode, or: $value.publicCode),
  );

  @override
  DashboardExamCopyWith<$R2, DashboardExam, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DashboardExamCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
