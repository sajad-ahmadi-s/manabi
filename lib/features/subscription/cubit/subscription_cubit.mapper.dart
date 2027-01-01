// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'subscription_cubit.dart';

class SubscriptionStateMapper extends ClassMapperBase<SubscriptionState> {
  SubscriptionStateMapper._();

  static SubscriptionStateMapper? _instance;
  static SubscriptionStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SubscriptionStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SubscriptionState';

  static SubscriptionStatus _$status(SubscriptionState v) => v.status;
  static const Field<SubscriptionState, SubscriptionStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: SubscriptionStatus.initial,
  );
  static QuotaSnapshot? _$quota(SubscriptionState v) => v.quota;
  static const Field<SubscriptionState, QuotaSnapshot> _f$quota = Field(
    'quota',
    _$quota,
    opt: true,
  );
  static SubscriptionPlan? _$selectedPlan(SubscriptionState v) =>
      v.selectedPlan;
  static const Field<SubscriptionState, SubscriptionPlan> _f$selectedPlan =
      Field('selectedPlan', _$selectedPlan, opt: true);
  static EntitlementStatus? _$entitlement(SubscriptionState v) => v.entitlement;
  static const Field<SubscriptionState, EntitlementStatus> _f$entitlement =
      Field('entitlement', _$entitlement, opt: true);
  static SubscriptionIssue? _$issue(SubscriptionState v) => v.issue;
  static const Field<SubscriptionState, SubscriptionIssue> _f$issue = Field(
    'issue',
    _$issue,
    opt: true,
  );

  @override
  final MappableFields<SubscriptionState> fields = const {
    #status: _f$status,
    #quota: _f$quota,
    #selectedPlan: _f$selectedPlan,
    #entitlement: _f$entitlement,
    #issue: _f$issue,
  };

  static SubscriptionState _instantiate(DecodingData data) {
    return SubscriptionState(
      status: data.dec(_f$status),
      quota: data.dec(_f$quota),
      selectedPlan: data.dec(_f$selectedPlan),
      entitlement: data.dec(_f$entitlement),
      issue: data.dec(_f$issue),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin SubscriptionStateMappable {
  SubscriptionStateCopyWith<
    SubscriptionState,
    SubscriptionState,
    SubscriptionState
  >
  get copyWith =>
      _SubscriptionStateCopyWithImpl<SubscriptionState, SubscriptionState>(
        this as SubscriptionState,
        $identity,
        $identity,
      );
  @override
  bool operator ==(Object other) {
    return SubscriptionStateMapper.ensureInitialized().equalsValue(
      this as SubscriptionState,
      other,
    );
  }

  @override
  int get hashCode {
    return SubscriptionStateMapper.ensureInitialized().hashValue(
      this as SubscriptionState,
    );
  }
}

extension SubscriptionStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SubscriptionState, $Out> {
  SubscriptionStateCopyWith<$R, SubscriptionState, $Out>
  get $asSubscriptionState => $base.as(
    (v, t, t2) => _SubscriptionStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SubscriptionStateCopyWith<
  $R,
  $In extends SubscriptionState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    SubscriptionStatus? status,
    QuotaSnapshot? quota,
    SubscriptionPlan? selectedPlan,
    EntitlementStatus? entitlement,
    SubscriptionIssue? issue,
  });
  SubscriptionStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SubscriptionStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SubscriptionState, $Out>
    implements SubscriptionStateCopyWith<$R, SubscriptionState, $Out> {
  _SubscriptionStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SubscriptionState> $mapper =
      SubscriptionStateMapper.ensureInitialized();
  @override
  $R call({
    SubscriptionStatus? status,
    Object? quota = $none,
    Object? selectedPlan = $none,
    Object? entitlement = $none,
    Object? issue = $none,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (quota != $none) #quota: quota,
      if (selectedPlan != $none) #selectedPlan: selectedPlan,
      if (entitlement != $none) #entitlement: entitlement,
      if (issue != $none) #issue: issue,
    }),
  );
  @override
  SubscriptionState $make(CopyWithData data) => SubscriptionState(
    status: data.get(#status, or: $value.status),
    quota: data.get(#quota, or: $value.quota),
    selectedPlan: data.get(#selectedPlan, or: $value.selectedPlan),
    entitlement: data.get(#entitlement, or: $value.entitlement),
    issue: data.get(#issue, or: $value.issue),
  );

  @override
  SubscriptionStateCopyWith<$R2, SubscriptionState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SubscriptionStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
