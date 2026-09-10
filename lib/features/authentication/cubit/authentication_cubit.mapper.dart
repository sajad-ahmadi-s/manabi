// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'authentication_cubit.dart';

class AuthenticationStateMapper extends ClassMapperBase<AuthenticationState> {
  AuthenticationStateMapper._();

  static AuthenticationStateMapper? _instance;
  static AuthenticationStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AuthenticationStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'AuthenticationState';

  static AuthenticationStatus _$status(AuthenticationState v) => v.status;
  static const Field<AuthenticationState, AuthenticationStatus> _f$status =
      Field('status', _$status, opt: true, def: AuthenticationStatus.initial);
  static AuthSession? _$session(AuthenticationState v) => v.session;
  static const Field<AuthenticationState, AuthSession> _f$session = Field(
    'session',
    _$session,
    opt: true,
  );
  static String? _$errorMessage(AuthenticationState v) => v.errorMessage;
  static const Field<AuthenticationState, String> _f$errorMessage = Field(
    'errorMessage',
    _$errorMessage,
    opt: true,
  );

  @override
  final MappableFields<AuthenticationState> fields = const {
    #status: _f$status,
    #session: _f$session,
    #errorMessage: _f$errorMessage,
  };

  static AuthenticationState _instantiate(DecodingData data) {
    return AuthenticationState(
      status: data.dec(_f$status),
      session: data.dec(_f$session),
      errorMessage: data.dec(_f$errorMessage),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static AuthenticationState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<AuthenticationState>(map);
  }

  static AuthenticationState fromJson(String json) {
    return ensureInitialized().decodeJson<AuthenticationState>(json);
  }
}

mixin AuthenticationStateMappable {
  String toJson() {
    return AuthenticationStateMapper.ensureInitialized()
        .encodeJson<AuthenticationState>(this as AuthenticationState);
  }

  Map<String, dynamic> toMap() {
    return AuthenticationStateMapper.ensureInitialized()
        .encodeMap<AuthenticationState>(this as AuthenticationState);
  }

  AuthenticationStateCopyWith<
    AuthenticationState,
    AuthenticationState,
    AuthenticationState
  >
  get copyWith =>
      _AuthenticationStateCopyWithImpl<
        AuthenticationState,
        AuthenticationState
      >(this as AuthenticationState, $identity, $identity);
  @override
  String toString() {
    return AuthenticationStateMapper.ensureInitialized().stringifyValue(
      this as AuthenticationState,
    );
  }

  @override
  bool operator ==(Object other) {
    return AuthenticationStateMapper.ensureInitialized().equalsValue(
      this as AuthenticationState,
      other,
    );
  }

  @override
  int get hashCode {
    return AuthenticationStateMapper.ensureInitialized().hashValue(
      this as AuthenticationState,
    );
  }
}

extension AuthenticationStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, AuthenticationState, $Out> {
  AuthenticationStateCopyWith<$R, AuthenticationState, $Out>
  get $asAuthenticationState => $base.as(
    (v, t, t2) => _AuthenticationStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class AuthenticationStateCopyWith<
  $R,
  $In extends AuthenticationState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    AuthenticationStatus? status,
    AuthSession? session,
    String? errorMessage,
  });
  AuthenticationStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _AuthenticationStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, AuthenticationState, $Out>
    implements AuthenticationStateCopyWith<$R, AuthenticationState, $Out> {
  _AuthenticationStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<AuthenticationState> $mapper =
      AuthenticationStateMapper.ensureInitialized();
  @override
  $R call({
    AuthenticationStatus? status,
    Object? session = $none,
    Object? errorMessage = $none,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (session != $none) #session: session,
      if (errorMessage != $none) #errorMessage: errorMessage,
    }),
  );
  @override
  AuthenticationState $make(CopyWithData data) => AuthenticationState(
    status: data.get(#status, or: $value.status),
    session: data.get(#session, or: $value.session),
    errorMessage: data.get(#errorMessage, or: $value.errorMessage),
  );

  @override
  AuthenticationStateCopyWith<$R2, AuthenticationState, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _AuthenticationStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

