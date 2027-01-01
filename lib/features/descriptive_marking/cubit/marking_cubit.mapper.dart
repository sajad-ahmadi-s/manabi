// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'marking_cubit.dart';

class MarkingStateMapper extends ClassMapperBase<MarkingState> {
  MarkingStateMapper._();

  static MarkingStateMapper? _instance;
  static MarkingStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MarkingStateMapper._());
      _t$_R0Mapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'MarkingState';

  static MarkingStatus _$status(MarkingState v) => v.status;
  static const Field<MarkingState, MarkingStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: MarkingStatus.initial,
  );
  static List<WrittenSubmission> _$items(MarkingState v) => v.items;
  static const Field<MarkingState, List<WrittenSubmission>> _f$items = Field(
    'items',
    _$items,
    opt: true,
    def: const [],
  );
  static WrittenSubmission? _$selected(MarkingState v) => v.selected;
  static const Field<MarkingState, WrittenSubmission> _f$selected = Field(
    'selected',
    _$selected,
    opt: true,
  );
  static int _$page(MarkingState v) => v.page;
  static const Field<MarkingState, int> _f$page = Field(
    'page',
    _$page,
    opt: true,
    def: 0,
  );
  static Uint8List? _$image(MarkingState v) => v.image;
  static const Field<MarkingState, Uint8List> _f$image = Field(
    'image',
    _$image,
    opt: true,
  );
  static MarkIssue? _$issue(MarkingState v) => v.issue;
  static const Field<MarkingState, MarkIssue> _f$issue = Field(
    'issue',
    _$issue,
    opt: true,
  );
  static MarkEvent? _$event(MarkingState v) => v.event;
  static const Field<MarkingState, MarkEvent> _f$event = Field(
    'event',
    _$event,
    opt: true,
  );
  static Map<String, MarkDraft> _$drafts(MarkingState v) => v.drafts;
  static const Field<MarkingState, Map<String, MarkDraft>> _f$drafts = Field(
    'drafts',
    _$drafts,
    opt: true,
    def: const {},
  );
  static bool _$locked(MarkingState v) => v.locked;
  static const Field<MarkingState, bool> _f$locked = Field(
    'locked',
    _$locked,
    opt: true,
    def: false,
  );
  static bool _$busy(MarkingState v) => v.busy;
  static const Field<MarkingState, bool> _f$busy = Field(
    'busy',
    _$busy,
    mode: FieldMode.member,
  );

  @override
  final MappableFields<MarkingState> fields = const {
    #status: _f$status,
    #items: _f$items,
    #selected: _f$selected,
    #page: _f$page,
    #image: _f$image,
    #issue: _f$issue,
    #event: _f$event,
    #drafts: _f$drafts,
    #locked: _f$locked,
    #busy: _f$busy,
  };

  static MarkingState _instantiate(DecodingData data) {
    return MarkingState(
      status: data.dec(_f$status),
      items: data.dec(_f$items),
      selected: data.dec(_f$selected),
      page: data.dec(_f$page),
      image: data.dec(_f$image),
      issue: data.dec(_f$issue),
      event: data.dec(_f$event),
      drafts: data.dec(_f$drafts),
      locked: data.dec(_f$locked),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin MarkingStateMappable {
  MarkingStateCopyWith<MarkingState, MarkingState, MarkingState> get copyWith =>
      _MarkingStateCopyWithImpl<MarkingState, MarkingState>(
        this as MarkingState,
        $identity,
        $identity,
      );
  @override
  bool operator ==(Object other) {
    return MarkingStateMapper.ensureInitialized().equalsValue(
      this as MarkingState,
      other,
    );
  }

  @override
  int get hashCode {
    return MarkingStateMapper.ensureInitialized().hashValue(
      this as MarkingState,
    );
  }
}

extension MarkingStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, MarkingState, $Out> {
  MarkingStateCopyWith<$R, MarkingState, $Out> get $asMarkingState =>
      $base.as((v, t, t2) => _MarkingStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class MarkingStateCopyWith<$R, $In extends MarkingState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    WrittenSubmission,
    ObjectCopyWith<$R, WrittenSubmission, WrittenSubmission>
  >
  get items;
  MapCopyWith<$R, String, MarkDraft, ObjectCopyWith<$R, MarkDraft, MarkDraft>>
  get drafts;
  $R call({
    MarkingStatus? status,
    List<WrittenSubmission>? items,
    WrittenSubmission? selected,
    int? page,
    Uint8List? image,
    MarkIssue? issue,
    MarkEvent? event,
    Map<String, MarkDraft>? drafts,
    bool? locked,
  });
  MarkingStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _MarkingStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, MarkingState, $Out>
    implements MarkingStateCopyWith<$R, MarkingState, $Out> {
  _MarkingStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<MarkingState> $mapper =
      MarkingStateMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    WrittenSubmission,
    ObjectCopyWith<$R, WrittenSubmission, WrittenSubmission>
  >
  get items => ListCopyWith(
    $value.items,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(items: v),
  );
  @override
  MapCopyWith<$R, String, MarkDraft, ObjectCopyWith<$R, MarkDraft, MarkDraft>>
  get drafts => MapCopyWith(
    $value.drafts,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(drafts: v),
  );
  @override
  $R call({
    MarkingStatus? status,
    List<WrittenSubmission>? items,
    Object? selected = $none,
    int? page,
    Object? image = $none,
    Object? issue = $none,
    Object? event = $none,
    Map<String, MarkDraft>? drafts,
    bool? locked,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (items != null) #items: items,
      if (selected != $none) #selected: selected,
      if (page != null) #page: page,
      if (image != $none) #image: image,
      if (issue != $none) #issue: issue,
      if (event != $none) #event: event,
      if (drafts != null) #drafts: drafts,
      if (locked != null) #locked: locked,
    }),
  );
  @override
  MarkingState $make(CopyWithData data) => MarkingState(
    status: data.get(#status, or: $value.status),
    items: data.get(#items, or: $value.items),
    selected: data.get(#selected, or: $value.selected),
    page: data.get(#page, or: $value.page),
    image: data.get(#image, or: $value.image),
    issue: data.get(#issue, or: $value.issue),
    event: data.get(#event, or: $value.event),
    drafts: data.get(#drafts, or: $value.drafts),
    locked: data.get(#locked, or: $value.locked),
  );

  @override
  MarkingStateCopyWith<$R2, MarkingState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _MarkingStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

typedef _t$_R0<A, B> = ({A feedback, B score});

class _t$_R0Mapper extends RecordMapperBase<_t$_R0> {
  static _t$_R0Mapper? _instance;
  _t$_R0Mapper._();

  static _t$_R0Mapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = _t$_R0Mapper._());
      MapperBase.addType(<A, B>(f) => f<({A feedback, B score})>());
    }
    return _instance!;
  }

  static dynamic _$feedback(_t$_R0 v) => v.feedback;
  static dynamic _arg$feedback<A, B>(f) => f<A>();
  static const Field<_t$_R0, dynamic> _f$feedback = Field(
    'feedback',
    _$feedback,
    arg: _arg$feedback,
  );
  static dynamic _$score(_t$_R0 v) => v.score;
  static dynamic _arg$score<A, B>(f) => f<B>();
  static const Field<_t$_R0, dynamic> _f$score = Field(
    'score',
    _$score,
    arg: _arg$score,
  );

  @override
  final MappableFields<_t$_R0> fields = const {
    #feedback: _f$feedback,
    #score: _f$score,
  };

  @override
  Function get typeFactory =>
      <A, B>(f) => f<_t$_R0<A, B>>();

  static _t$_R0<A, B> _instantiate<A, B>(DecodingData<_t$_R0> data) {
    return (feedback: data.dec(_f$feedback), score: data.dec(_f$score));
  }

  @override
  final Function instantiate = _instantiate;

  static _t$_R0<A, B> fromMap<A, B>(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<_t$_R0<A, B>>(map);
  }

  static _t$_R0<A, B> fromJson<A, B>(String json) {
    return ensureInitialized().decodeJson<_t$_R0<A, B>>(json);
  }
}
