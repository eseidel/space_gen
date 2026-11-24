// GENERATED CODE - DO NOT MODIFY BY HAND.
// Run `dart run tool/embed_templates.dart` to regenerate from `lib/templates/`.

// Embedded verbatim from `lib/templates/`; template lines can exceed 80 cols.
// ignore_for_file: lines_longer_than_80_chars

const Map<String, String> embeddedTemplates = {
  '_multi_status_response.mustache': '''
sealed class {{ typeName }} {
    const {{ typeName }}();
}

{{#wrapperClassDefs}}
{{#hasBody}}
@immutable
final class {{ wrapperTypeName }} extends {{ typeName }} {
    const {{ wrapperTypeName }}(this.value);

    final {{{ valueType }}} value;

    @override
    int get hashCode => value.hashCode;

    @override
    bool operator ==(Object other) {
        if (identical(this, other)) return true;
        return other is {{ wrapperTypeName }} && value == other.value;
    }
}
{{/hasBody}}
{{^hasBody}}
@immutable
final class {{ wrapperTypeName }} extends {{ typeName }} {
    const {{ wrapperTypeName }}();

    @override
    int get hashCode => {{ statusCode }};

    @override
    bool operator ==(Object other) => other is {{ wrapperTypeName }};
}
{{/hasBody}}

{{/wrapperClassDefs}}
''',
  '_one_of_maybe_from_json.mustache': '''
/// Convenience to create a nullable type from a nullable json object.
/// Useful when parsing optional fields.
static {{ nullableTypeName }} maybeFromJson({{{ maybeFromJsonParamType }}} json) {
    if (json == null) {
        return null;
    }
    return {{ typeName }}.fromJson(json);
}
''',
  '_one_of_wrapper.mustache': '''
@immutable
final class {{{ wrapperTypeName }}} extends {{ typeName }} {
{{#positionalBoolIgnore}}
    // The wrapper has a single positional arg by design — naming it
    // would force `Wrapper(value: x)` at every call site, which buys
    // nothing for a one-field shim.
    // ignore: avoid_positional_boolean_parameters
{{/positionalBoolIgnore}}
    const {{{ wrapperTypeName }}}(this.value);

    final {{{ valueType }}} value;

    @override
    {{{ toJsonReturnType }}} toJson() => {{{ toJsonBody }}};

    @override
    int get hashCode => value.hashCode;

    @override
    bool operator ==(Object other) {
        if (identical(this, other)) return true;
        return other is {{{ wrapperTypeName }}} && value == other.value;
    }
}
''',
  'add_imports.mustache': '''
{{#imports}}import '{{{path}}}'{{#asName}} as {{{asName}}}{{/asName}};
{{/imports}}
{{{content}}}''',
  'analysis_options.mustache': '''
include: package:very_good_analysis/analysis_options.yaml
analyzer:
  errors:
    # This triggers even from the same class, which is too much.
    # See also https://github.com/dart-lang/sdk/issues/61037
    deprecated_member_use_from_same_package: ignore
linter:
  rules:
    # We do not generate docs yet.
    public_member_api_docs: false
    # OpenAPI has no deprecation messages.
    provide_deprecation_message: false
    # Some specs contain code blocks which are not properly annotated.
    # There isn't a great solution for us to fix them, so we ignore the lint.
    missing_code_block_language_in_doc_comment: false
{{#screamingCapsEnums}}
    # When using SCREAMING_CAPS for enum values, we need to disable this rule.
    constant_identifier_names: false
{{/screamingCapsEnums}}
{{#mutableModels}}
    # When quirking to have mutable models, we need to disable this rule.
    avoid_equals_and_hash_code_on_mutable_classes: false
{{/mutableModels}}''',
  'api.mustache': '''
{{#endpoints}}
{{#multiStatus}}
{{> _multi_status_response}}
{{/multiStatus}}
{{/endpoints}}
{{{ api_doc_comment }}}class {{ className }} {
    {{ className }}(ApiClient? client) : client = client ?? ApiClient();

    final ApiClient client;

    {{#endpoints}}
    {{{ endpoint_doc_comment }}}Future<{{{ returnType }}}> {{{ methodName }}}(
        {{#positionalParameters}}
        {{{ type }}} {{{ dartName }}},
        {{/positionalParameters}}
        {{#hasNamedParameters}}
        { {{#namedParameters}}{{#required}}required {{{ type }}}{{/required}}{{^required}}{{{ nullableType }}}{{/required}} {{{ dartName }}}{{#hasDefaultValue}} = {{{ defaultValue }}}{{/hasDefaultValue}},{{/namedParameters}} }
        {{/hasNamedParameters}}
    ) async {
        {{{ validationStatements }}}{{{ multipartAssembly }}}final {{{ responseVar }}} = await {{{ clientRef }}}.{{{invokeMethodName}}}(
{{{ invokeArgs }}}
        );

        if ({{{ responseVar }}}.statusCode >= HttpStatus.badRequest) {
            {{#hasErrorType}}
            throw ApiException<{{{ errorType }}}>(
                {{{ responseVar }}}.statusCode,
                {{{ responseVar }}}.body,
                body: {{{ errorFromJson }}},
            );
            {{/hasErrorType}}
            {{^hasErrorType}}
            throw ApiException<Object?>({{{ responseVar }}}.statusCode, {{{ responseVar }}}.body);
            {{/hasErrorType}}
        }
{{^isVoidReturn}}
{{#multiStatus}}

        return switch ({{{ responseVar }}}.statusCode) {
{{#switchCases}}
            {{ statusCode }} => {{{ construction }}},
{{/switchCases}}
            _ => throw ApiException<Object?>.unhandled({{{ responseVar }}}.statusCode),
        };
{{/multiStatus}}
{{^multiStatus}}

        if ({{{ responseVar }}}.body.isNotEmpty) {
            return {{{ responseFromJson }}};
        }

        throw ApiException<Object?>.unhandled({{{ responseVar }}}.statusCode);
{{/multiStatus}}
{{/isVoidReturn}}
    }
    {{/endpoints}}
}
''',
  'api_client.dart': r'''
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart';
import 'package:space_gen/templates/api_exception.dart';
import 'package:space_gen/templates/auth.dart';

export 'package:space_gen/templates/auth.dart';

/// The HTTP methods supported by the API.
enum Method {
  delete,
  get,
  patch,
  post,
  put;

  /// Whether the method supports a request body.
  bool get supportsBody => this != get && this != delete;
}

/// Content type of a request body passed to [ApiClient.invokeApi].
///
/// [json] bodies are JSON-encoded and sent with `Content-Type:
/// application/json`; [octetStream] and [textPlain] pass the body through
/// unchanged and set the matching `Content-Type` header.
/// [multipartFormData] is a marker value — the actual send path lives in
/// [ApiClient.invokeApiMultipart], which sets the `Content-Type` with a
/// generated boundary itself.
/// [formUrlEncoded] bodies are passed to [ApiClient.invokeApi] as a
/// `Map<String, String>`; the `http` package encodes it as
/// `key=value&...` form fields.
enum BodyContentType {
  json('application/json'),
  multipartFormData('multipart/form-data'),
  octetStream('application/octet-stream'),
  textPlain('text/plain'),
  formUrlEncoded('application/x-www-form-urlencoded');

  const BodyContentType(this.value);

  final String value;
}

/// Grafts an operation [path] onto [baseUri], keeping baseUri's own
/// path and discarding its query and fragment.
///
/// The method we wish `Uri` had. `Uri` can set a query but never clear
/// one (no `removeQuery()` to match `removeFragment()`), which is the
/// only reason these fields are copied by hand — if that ever lands,
/// this collapses to `baseUri.replace(path: ...).removeQuery()`. The
/// obvious alternatives (`resolveUri`, `pathSegments:`) are wrong for
/// subtler reasons; see
/// https://github.com/eseidel/space_gen/issues/139.
Uri _appendPath(Uri baseUri, String path) {
  // [path] is absolute, so a trailing slash would emit an empty `//`.
  final basePath = baseUri.path.endsWith('/')
      ? baseUri.path.substring(0, baseUri.path.length - 1)
      : baseUri.path;
  return Uri(
    scheme: baseUri.scheme,
    userInfo: baseUri.userInfo,
    host: baseUri.host,
    port: baseUri.port,
    path: '$basePath$path',
  );
}

/// The client interface for the API.
/// Subclasses can override [invokeApi] to add custom behavior.
class ApiClient {
  ApiClient({
    Uri? baseUri,
    Client? client,
    this.defaultHeaders = const {},
    this.readSecret,
  }) : baseUri = baseUri ?? Uri.parse('TEMPLATE_BASE_URI'),
       client = client ?? Client();

  final Uri baseUri;
  final Client client;
  final Map<String, String> defaultHeaders;
  final String? Function(String name)? readSecret;

  Uri _resolveUri({
    required String path,
    required Map<String, List<String>> queryParameters,
    required ResolvedAuth auth,
  }) {
    // baseUri can contain a path, so we need to resolve the passed path
    // relative to it.  The passed path will always be absolute (leading slash)
    // but should be interpreted as relative to the baseUri.
    // baseUri's query is dropped here and re-enters via [mergedParameters].
    final uri = _appendPath(baseUri, path);
    // Single-shape map: every value is a `List<String>`. `Uri.replace`
    // spreads each list across repeated keys, so a 1-element list yields
    // `?k=v` and an N-element list yields `?k=v1&k=v2&…` (the OpenAPI
    // default style=form, explode=true). baseUri's pre-parsed parameters
    // arrive as `Map<String, List<String>>` via `queryParametersAll`, so
    // they merge cleanly without per-key wrapping.
    final mergedParameters = <String, List<String>>{
      ...baseUri.queryParametersAll,
      ...queryParameters,
    };
    auth.applyToParams(mergedParameters);
    // `Uri.replace(queryParameters: {})` always appends a trailing `?`,
    // so skip it when there's nothing to add — endpoints with no query
    // params would otherwise ship URLs ending in `?` for no reason.
    if (mergedParameters.isEmpty) return uri;
    return uri.replace(queryParameters: mergedParameters);
  }

  Map<String, String>? _resolveHeaders({
    required BodyContentType? bodyContentType,
    required ResolvedAuth auth,
    required Map<String, String> headerParameters,
  }) {
    final headers = <String, String>{
      ...defaultHeaders,
      if (bodyContentType != null) 'Content-Type': bodyContentType.value,
      ...headerParameters,
    };

    // Apply auth after base headers so that headers can still be empty and
    // we can return null below.
    auth.applyToHeaders(headers);

    // Just pass null to http if we have no headers to set.
    // This makes our calls match openapi (and thus our tests pass).
    return headers.isEmpty ? null : headers;
  }

  /// Resolve an [AuthRequest] into a [ResolvedAuth].
  /// Override this to add custom auth handling.
  ResolvedAuth resolveAuth(AuthRequest? authRequest) {
    if (authRequest == null) {
      return const ResolvedAuth.noAuth();
    }
    String? getSecret(String name) => readSecret?.call(name);
    return authRequest.resolve(getSecret);
  }

  /// Wraps a request send with the common exception → [ApiException]
  /// mapping used by all `invokeApi*` methods.
  Future<Response> _sendWithExceptionMapping({
    required Method method,
    required String path,
    required Future<Response> Function() send,
  }) async {
    try {
      return await send();
    } on SocketException catch (error, trace) {
      throw ApiException<Object?>.withInner(
        HttpStatus.badRequest,
        'Socket operation failed: $method $path',
        error,
        trace,
      );
    } on TlsException catch (error, trace) {
      throw ApiException<Object?>.withInner(
        HttpStatus.badRequest,
        'TLS/SSL communication failed: $method $path',
        error,
        trace,
      );
    } on IOException catch (error, trace) {
      throw ApiException<Object?>.withInner(
        HttpStatus.badRequest,
        'I/O operation failed: $method $path',
        error,
        trace,
      );
    } on ClientException catch (error, trace) {
      throw ApiException<Object?>.withInner(
        HttpStatus.badRequest,
        'HTTP connection failed: $method $path',
        error,
        trace,
      );
    } on Exception catch (error, trace) {
      throw ApiException<Object?>.withInner(
        HttpStatus.badRequest,
        'Exception occurred: $method $path',
        error,
        trace,
      );
    }
  }

  Future<Response> invokeApi({
    required Method method,
    required String path,
    Map<String, List<String>> queryParameters = const {},
    // Body is nullable to allow for post requests which have an optional body
    // to not have to generate two separate calls depending on whether the
    // body is present or not.
    Object? body,
    BodyContentType bodyContentType = BodyContentType.json,
    Map<String, String> headerParameters = const {},
    AuthRequest? authRequest,
  }) async {
    if (!method.supportsBody && body != null) {
      throw ArgumentError('Body is not allowed for ${method.name} requests');
    }

    final auth = resolveAuth(authRequest);
    final uri = _resolveUri(
      path: path,
      queryParameters: queryParameters,
      auth: auth,
    );
    // Only the JSON path runs through jsonEncode; binary/text bodies pass
    // through so the receiving server gets the bytes/string as-written. A
    // form-urlencoded body arrives here as a `Map<String, String>`, which
    // `http` encodes as `key=value&...` when it sees a Map body.
    final Object? encodedBody;
    if (body == null) {
      encodedBody = null;
    } else if (bodyContentType == BodyContentType.json) {
      encodedBody = jsonEncode(body);
    } else {
      encodedBody = body;
    }
    final headers = _resolveHeaders(
      bodyContentType: body != null ? bodyContentType : null,
      headerParameters: headerParameters,
      auth: auth,
    );

    return _sendWithExceptionMapping(
      method: method,
      path: path,
      send: () => switch (method) {
        Method.delete => client.delete(uri, headers: headers),
        Method.get => client.get(uri, headers: headers),
        Method.patch => client.patch(uri, headers: headers, body: encodedBody),
        Method.post => client.post(uri, headers: headers, body: encodedBody),
        Method.put => client.put(uri, headers: headers, body: encodedBody),
      },
    );
  }

  /// Send a `multipart/form-data` request built from [fields] (text parts)
  /// and [files] (file parts). The `Content-Type` header is set by
  /// [MultipartRequest] itself, including the generated boundary — do not
  /// pass one via [headerParameters].
  Future<Response> invokeApiMultipart({
    required Method method,
    required String path,
    required Map<String, String> fields,
    required List<MultipartFile> files,
    Map<String, List<String>> queryParameters = const {},
    Map<String, String> headerParameters = const {},
    AuthRequest? authRequest,
  }) async {
    if (!method.supportsBody) {
      throw ArgumentError(
        'Multipart body is not allowed for ${method.name} requests',
      );
    }

    final auth = resolveAuth(authRequest);
    final uri = _resolveUri(
      path: path,
      queryParameters: queryParameters,
      auth: auth,
    );

    // MultipartRequest generates its own Content-Type with boundary, so
    // pass null here to avoid appending application/json.
    final headers = _resolveHeaders(
      bodyContentType: null,
      headerParameters: headerParameters,
      auth: auth,
    );

    final request = MultipartRequest(method.name.toUpperCase(), uri)
      ..fields.addAll(fields)
      ..files.addAll(files);
    if (headers != null) {
      request.headers.addAll(headers);
    }

    return _sendWithExceptionMapping(
      method: method,
      path: path,
      send: () async {
        final streamed = await client.send(request);
        return Response.fromStream(streamed);
      },
    );
  }
}
''',
  'api_exception.dart': r'''
import 'package:meta/meta.dart';

/// An exception thrown by the API client.
///
/// This is a wrapper around the underlying network exceptions.
/// This is used to provide a standard exception type for clients to handle.
///
/// The generic `T` is the parsed body of the error response, as declared by
/// the operation's `default:` (or error) response in the OpenAPI spec. For
/// operations that do not declare a typed error body, `T` is `dynamic` and
/// [body] is always null.
@immutable
class ApiException<T> implements Exception {
  const ApiException(this.code, this.message, {this.body})
    : innerException = null,
      stackTrace = null;

  const ApiException.unhandled(this.code)
    : message = 'Unhandled response',
      body = null,
      innerException = null,
      stackTrace = null;

  const ApiException.withInner(
    this.code,
    this.message,
    this.innerException,
    this.stackTrace,
  ) : body = null;

  final int code;
  final String? message;

  /// The parsed error body, if the operation's `default:` response declared
  /// a schema. Null otherwise.
  final T? body;
  final Exception? innerException;
  final StackTrace? stackTrace;

  @override
  String toString() {
    if (message == null) {
      return 'ApiException';
    }
    if (innerException == null) {
      return 'ApiException $code: $message';
    }
    return 'ApiException $code: $message '
        '(Inner exception: $innerException)\n\n$stackTrace';
  }
}

/// Validates a number against the constraints a schema declares for it.
///
/// [validate] is the sugar the generator emits: one call carrying every bound
/// the schema sets, each argument omitted when it doesn't. It just forwards to
/// the single-rule methods below, which are equally usable on their own.
extension ValidateNumber on num {
  void validate({
    num? min,
    num? max,
    num? exclusiveMin,
    num? exclusiveMax,
    num? multipleOf,
  }) {
    if (min != null) validateMinimum(min);
    if (max != null) validateMaximum(max);
    if (exclusiveMin != null) validateExclusiveMinimum(exclusiveMin);
    if (exclusiveMax != null) validateExclusiveMaximum(exclusiveMax);
    if (multipleOf != null) validateMultipleOf(multipleOf);
  }

  /// Validates that the value is one of [enumValues] — the members of a
  /// nameless integer `enum`, which is generated as a newtype over `int`.
  /// This is its own call rather than a [validate] argument: an int enum
  /// never also carries range bounds, so membership is the only rule. Unlike
  /// the range checks, an out-of-set value is a parse failure (the wire
  /// carried a value the type does not name), so it throws [FormatException]
  /// to match how a generated `fromJson` reports malformed input.
  void validateEnumValues(List<num> enumValues) {
    if (!enumValues.contains(this)) {
      throw FormatException('$this is not one of $enumValues');
    }
  }

  void validateMinimum(num minimum) {
    if (this < minimum) {
      throw Exception('must be greater than or equal to $minimum');
    }
  }

  void validateMaximum(num maximum) {
    if (this > maximum) {
      throw Exception('must be less than or equal to $maximum');
    }
  }

  void validateExclusiveMinimum(num minimum) {
    if (this <= minimum) {
      throw Exception('must be greater than $minimum');
    }
  }

  void validateExclusiveMaximum(num maximum) {
    if (this >= maximum) {
      throw Exception('must be less than $maximum');
    }
  }

  void validateMultipleOf(num multiple) {
    if (this % multiple != 0) {
      throw Exception('must be a multiple of $multiple');
    }
  }
}

/// Validates a string against the constraints a schema declares for it.
///
/// See [ValidateNumber] — [validate] is sugar over the single-rule methods.
extension ValidateString on String {
  void validate({int? minLength, int? maxLength, String? pattern}) {
    if (minLength != null) validateMinimumLength(minLength);
    if (maxLength != null) validateMaximumLength(maxLength);
    if (pattern != null) validatePattern(pattern);
  }

  void validateMinimumLength(int minimum) {
    if (length < minimum) {
      throw Exception('must be at least $minimum characters long');
    }
  }

  void validateMaximumLength(int maximum) {
    if (length > maximum) {
      throw Exception('must be at most $maximum characters long');
    }
  }

  void validatePattern(String pattern) {
    if (!RegExp(pattern).hasMatch(this)) {
      throw Exception('must match the pattern $pattern');
    }
  }
}

/// Validates a list against the constraints a schema declares for it.
///
/// See [ValidateNumber] — [validate] is sugar over the single-rule methods.
extension ValidateArray<T> on List<T> {
  void validate({int? minItems, int? maxItems, bool unique = false}) {
    if (minItems != null) validateMinimumItems(minItems);
    if (maxItems != null) validateMaximumItems(maxItems);
    if (unique) validateUniqueItems();
  }

  void validateMinimumItems(int minimum) {
    if (length < minimum) {
      throw Exception('must be at least $minimum items long');
    }
  }

  void validateMaximumItems(int maximum) {
    if (length > maximum) {
      throw Exception('must be at most $maximum items long');
    }
  }

  void validateUniqueItems() {
    if (toSet().length != length) {
      throw Exception('must contain unique items');
    }
  }
}
''',
  'auth.dart': r'''
import 'package:meta/meta.dart';

/// An exception thrown when a required secret is missing.
class MissingSecretsException implements Exception {
  /// Create a new [MissingSecretsException].
  const MissingSecretsException(
    this.auth, [
    this.message = 'Missing required secrets for auth',
  ]);

  /// The auth request that is missing secrets.
  final AuthRequest auth;

  /// The message of the exception.
  final String message;

  @override
  String toString() => 'MissingSecretsException: $message';
}

/// The resolved headers and parameters for an auth request.
@immutable
class ResolvedAuth {
  /// Create a new [ResolvedAuth].
  const ResolvedAuth({
    required this.headers,
    required this.params,
    required this.cookies,
  });

  /// Create a new [ResolvedAuth] with no headers or parameters.
  const ResolvedAuth.noAuth()
    : this(headers: const {}, params: const {}, cookies: const {});

  /// The headers of the resolved auth.
  final Map<String, String> headers;

  /// The parameters of the resolved auth.
  final Map<String, String> params;

  /// The cookies of the resolved auth, keyed by cookie name.
  ///
  /// Kept separate from [headers] because every cookie shares the single
  /// `Cookie` header: merging two cookie-bearing auths has to concatenate
  /// them rather than let the later one replace the earlier.
  final Map<String, String> cookies;

  /// Apply the resolved auth to the given headers.
  void applyToHeaders(Map<String, String> headers) {
    headers.addAll(this.headers);
    if (cookies.isNotEmpty) {
      headers['Cookie'] = cookies.entries
          .map((e) => '${e.key}=${e.value}')
          .join('; ');
    }
  }

  /// Apply the resolved auth to the given parameters. The generated
  /// client builds a `Map<String, List<String>>` (every value a list, so
  /// `Uri.replace` can spread arrays across repeated keys). Auth-injected
  /// values are always single scalar strings, so they wrap into a
  /// 1-element list at the boundary.
  void applyToParams(Map<String, List<String>> params) {
    for (final entry in this.params.entries) {
      params[entry.key] = [entry.value];
    }
  }

  /// Merge the given [ResolvedAuth] with the current [ResolvedAuth].
  ResolvedAuth merge(ResolvedAuth other) {
    // Should this error when replacing an existing header or parameter?
    return ResolvedAuth(
      headers: {...headers, ...other.headers},
      params: {...params, ...other.params},
      cookies: {...cookies, ...other.cookies},
    );
  }
}

/// An abstract class representing an auth request.
@immutable
abstract class AuthRequest {
  const AuthRequest();

  /// Used to check if the getSecret function has all the secrets for this auth.
  bool haveSecrets(String? Function(String name) getSecret);

  /// Used to resolve the auth using the getSecret function.
  ResolvedAuth resolve(String? Function(String name) getSecret);
}

/// An auth request that does nothing.
@immutable
class NoAuth extends AuthRequest {
  /// Create a new [NoAuth].
  const NoAuth();

  /// Always returns true since no auth is required.
  @override
  bool haveSecrets(String? Function(String name) getSecret) => true;

  /// Returns a [ResolvedAuth] with no headers or parameters.
  @override
  ResolvedAuth resolve(String? Function(String name) getSecret) =>
      const ResolvedAuth.noAuth();
}

/// An auth request that is a one of any of the given auth requests.
@immutable
class OneOfAuth extends AuthRequest {
  const OneOfAuth(this.auths);

  /// The auth requests that are a one of.
  final List<AuthRequest> auths;

  /// Returns true if any of the auth requests have all the secrets.
  @override
  bool haveSecrets(String? Function(String name) getSecret) =>
      auths.any((e) => e.haveSecrets(getSecret));

  /// Returns the resolved auth for the first auth request that has all
  /// necessary secrets.
  @override
  ResolvedAuth resolve(String? Function(String name) getSecret) {
    // Walk the auths in order, see if we have all secrets for any of them
    // if so, return the resolved auth for that auth.
    for (final auth in auths) {
      if (auth.haveSecrets(getSecret)) {
        return auth.resolve(getSecret);
      }
    }
    // If we get here, we don't have all the secrets for any of the auths.
    return throw MissingSecretsException(this);
  }
}

/// An auth request that is all of any of the given auth requests.
@immutable
class AllOfAuth extends AuthRequest {
  /// Create a new [AllOfAuth].
  const AllOfAuth(this.auths);

  /// The auth requests that are all of.
  final List<AuthRequest> auths;

  /// Returns true if all of the auth requests have all the secrets.
  @override
  bool haveSecrets(String? Function(String name) getSecret) =>
      auths.every((e) => e.haveSecrets(getSecret));

  /// Returns the resolved auth for the first auth request that has all
  /// necessary secrets.
  @override
  ResolvedAuth resolve(String? Function(String name) getSecret) {
    var resolved = const ResolvedAuth.noAuth();
    for (final auth in auths) {
      resolved = resolved.merge(auth.resolve(getSecret));
    }
    return resolved;
  }
}

/// An auth request that requires a secret.
@immutable
abstract class SecretAuth extends AuthRequest {
  const SecretAuth({required this.secretName});

  /// The name of the secret.
  final String secretName;

  @override
  bool haveSecrets(String? Function(String name) getSecret) =>
      getSecret(secretName) != null;
}

/// An HTTP authentication scheme.
@immutable
class HttpAuth extends SecretAuth {
  /// Create a new HTTP authentication scheme.
  const HttpAuth({required this.scheme, required super.secretName});

  /// The scheme to use when sending the HTTP token.
  final String scheme;

  @override
  ResolvedAuth resolve(String? Function(String name) getSecret) {
    final secret = getSecret(secretName);
    if (secret == null) {
      throw MissingSecretsException(this);
    }
    return ResolvedAuth(
      headers: {'Authorization': '$scheme $secret'},
      params: const {},
      cookies: const {},
    );
  }
}

/// Where an API key is sent on the request.
enum ApiKeyLocation { query, header, cookie }

/// An API key authentication scheme.
@immutable
class ApiKeyAuth extends SecretAuth {
  const ApiKeyAuth({
    required this.name,
    required this.sendIn,
    required super.secretName,
  });

  /// The key name used when sending the API key.
  final String name;

  /// Where to send the API key.
  final ApiKeyLocation sendIn;

  @override
  ResolvedAuth resolve(String? Function(String name) getSecret) {
    final secret = getSecret(secretName);
    if (secret == null) {
      throw MissingSecretsException(this);
    }
    return switch (sendIn) {
      ApiKeyLocation.header => ResolvedAuth(
        headers: {name: secret},
        params: const {},
        cookies: const {},
      ),
      ApiKeyLocation.query => ResolvedAuth(
        headers: const {},
        params: {name: secret},
        cookies: const {},
      ),
      ApiKeyLocation.cookie => ResolvedAuth(
        headers: const {},
        params: const {},
        cookies: {name: secret},
      ),
    };
  }
}
''',
  'client.mustache': '''
import 'package:{{packageName}}/api.dart';

class {{clientClassName}} {
  {{clientClassName}}({ApiClient? client}) : client = client ?? ApiClient();

  final ApiClient client;

  {{#apis}}
  {{apiClassName}} get {{apiName}} => {{apiClassName}}(client);
  {{/apis}}
}
''',
  'cspell.config.mustache': r'''
$schema: https://raw.githubusercontent.com/streetsidesoftware/cspell/main/cspell.schema.json
version: "0.2"
{{#hasMisspellings}}
words:
  {{#misspellings}}
  - {{.}}
  {{/misspellings}}
{{/hasMisspellings}}''',
  'date.dart': r'''
import 'package:meta/meta.dart';

/// An RFC 3339 full-date (`YYYY-MM-DD`): a calendar day, with no time and no
/// timezone.
///
/// Deliberately a plain year/month/day value class rather than a wrapper around
/// [DateTime]. A [DateTime] is a specific *instant*, so any date backed by one
/// leaks a timezone bug that no normalization can close: stored as UTC midnight
/// it reads as the *previous day* under `.toLocal()` in negative-offset zones;
/// stored as local midnight it breaks the wire round-trip and hits the DST
/// "no midnight" gap. A date is not an instant, so this type does not hold one.
/// Converting to a [DateTime] therefore forces you to choose the timezone
/// explicitly — [toUtcDateTime] / [toLocalDateTime], no silent default.
///
/// Dart core has no date-only type (see https://github.com/dart-lang/sdk/issues/49426);
/// if it gains one, this becomes an alias for it.
@immutable
class Date implements Comparable<Date> {
  const Date(this.year, this.month, this.day);

  /// Parses an RFC 3339 full-date. Only the calendar components are read — the
  /// string is never treated as an instant — so the result is timezone-free.
  factory Date.fromJson(String json) {
    final dateTime = DateTime.parse(json);
    return Date(dateTime.year, dateTime.month, dateTime.day);
  }

  /// Nullable convenience for optional fields.
  static Date? maybeFromJson(String? json) =>
      json == null ? null : Date.fromJson(json);

  final int year;
  final int month;
  final int day;

  String toJson() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  /// This date at midnight UTC. You must pick the timezone; no silent default.
  DateTime toUtcDateTime() => DateTime.utc(year, month, day);

  /// This date at midnight in the local timezone.
  DateTime toLocalDateTime() => DateTime(year, month, day);

  @override
  bool operator ==(Object other) =>
      other is Date &&
      year == other.year &&
      month == other.month &&
      day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  /// Zero-padded [toJson] compares lexicographically == chronologically.
  @override
  int compareTo(Date other) => toJson().compareTo(other.toJson());

  @override
  String toString() => toJson();
}
''',
  'gitignore.mustache': '''
# https://dart.dev/guides/libraries/private-files
# Created by `dart pub`
.dart_tool/
.packages
# Typically libraries do not check in pubspec.lock, only applications.
pubspec.lock''',
  'model_helpers.mustache': r'''
{{#needsBase64Imports}}
import 'dart:convert';
import 'dart:typed_data';
{{/needsBase64Imports}}
{{#needsCollectionImport}}
import 'package:collection/collection.dart';
{{/needsCollectionImport}}
{{#needsUriPackageImport}}
import 'package:uri/uri.dart';
{{/needsUriPackageImport}}

{{#maybeParseDateTime}}
/// Parse a nullable string as a DateTime.
DateTime? maybeParseDateTime(String? value) {
  if (value == null) {
    return null;
  }
  return DateTime.parse(value);
}
{{/maybeParseDateTime}}

{{#maybeParseUri}}
/// Parse a nullable string as a Uri.
Uri? maybeParseUri(String? value) {
  if (value == null) {
    return null;
  }
  return Uri.parse(value);
}
{{/maybeParseUri}}

{{#maybeParseUriTemplate}}
/// Parse a nullable string as a UriTemplate.
UriTemplate? maybeParseUriTemplate(String? value) {
  if (value == null) {
    return null;
  }
  return UriTemplate(value);
}
{{/maybeParseUriTemplate}}

{{#maybeBase64Encode}}
/// Encodes nullable bytes as a nullable base64 string. Used by
/// generated `toJson` for `contentEncoding: base64` fields. Takes
/// `List<int>?` rather than `Uint8List?` so it accepts both the
/// generator's `Uint8List` type and any subtype the user passes in.
String? maybeBase64Encode(List<int>? bytes) {
  if (bytes == null) return null;
  return base64.encode(bytes);
}
{{/maybeBase64Encode}}

{{#maybeBase64Decode}}
/// Decodes a nullable base64 string into bytes. Used by generated
/// `fromJson` for `contentEncoding: base64` fields.
Uint8List? maybeBase64Decode(String? value) {
  if (value == null) return null;
  return base64.decode(value);
}
{{/maybeBase64Decode}}

{{#parseFromJson}}
/// Runs [build] to construct a `fromJson`-parsed value of type [T],
/// converting any `TypeError` (e.g. an unexpected null or a cast
/// failure on a required field) into a `FormatException` that names
/// the class and includes the offending JSON. Generated `fromJson`
/// factories delegate to this so callers that catch `Exception`
/// treat malformed bodies as a parse error, not a crash.
T parseFromJson<T>(
  String className,
  Map<String, dynamic> json,
  T Function() build,
) {
  try {
    return build();
    // Rewrapping TypeError as FormatException is the whole point.
    // ignore: avoid_catching_errors
  } on TypeError catch (error) {
    throw FormatException('Failed to parse $className from JSON: $error', json);
  }
}
{{/parseFromJson}}

{{#checkedKey}}
/// Reads a key that is required to be present in [json] but whose value
/// may legitimately be null (OpenAPI 3.1 `type: [T, "null"]` combined
/// with `required`). A plain `json[key] as T?` cast would otherwise
/// accept a missing key as a null value, silently violating `required`.
/// Throws [FormatException] when the key is absent.
dynamic checkedKey(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key)) {
    throw FormatException("Missing required key '$key'", json);
  }
  return json[key];
}
{{/checkedKey}}

{{#listsEqual}}
/// Check if two nullable lists are deeply equal.
bool listsEqual<T>(List<T>? a, List<T>? b) {
  final deepEquals = const DeepCollectionEquality().equals;
  return deepEquals(a, b);
}
{{/listsEqual}}

{{#mapsEqual}}
/// Check if two nullable maps are deeply equal.
bool mapsEqual<K, V>(Map<K, V>? a, Map<K, V>? b) {
  final deepEquals = const DeepCollectionEquality().equals;
  return deepEquals(a, b);
}
{{/mapsEqual}}

{{#listHash}}
/// A deep hash of a nullable list — consistent with [listsEqual].
/// Two lists that compare equal under [listsEqual] produce the same
/// hash. Null hashes to 0.
int listHash<T>(List<T>? list) {
  if (list == null) return 0;
  return const DeepCollectionEquality().hash(list);
}
{{/listHash}}

{{#mapHash}}
/// A deep hash of a nullable map — consistent with [mapsEqual].
/// Two maps that compare equal under [mapsEqual] produce the same
/// hash. Null hashes to 0.
int mapHash<K, V>(Map<K, V>? map) {
  if (map == null) return 0;
  return const DeepCollectionEquality().hash(map);
}
{{/mapHash}}
''',
  'public_api.mustache': '''
{{#imports}}
import '{{{.}}}';
{{/imports}}

{{#exports}}
{{#separatorBefore}}

{{/separatorBefore}}
export '{{{path}}}'{{#hasShow}} show {{{shownTypes}}}{{/hasShow}};
{{/exports}}
''',
  'pubspec.mustache': '''
# Autogenerated file.  Do not edit by hand.
name: {{packageName}}
version: 1.0.0

environment:
  sdk: '>=3.10.0 <4.0.0'

dependencies:
  collection: ^1.19.0
  http: ^1.4.0
  meta: ^1.16.0
  uri: ^1.0.0

dev_dependencies:
  test: ^1.26.0
  very_good_analysis: ^9.0.0
''',
  'schema_array_newtype.mustache': '''
{{{ doc_comment }}}extension type const {{{ typeName }}}._({{{ valueType }}} value)
    implements {{{ valueType }}} {
{{#hasValidations}}
    {{ typeName }}(this.value) {
        {{{ validationBody }}}
    }
{{/hasValidations}}
{{^hasValidations}}
    const {{ typeName }}(this.value);
{{/hasValidations}}

    factory {{ typeName }}.fromJson(List<dynamic> json) =>
        {{ typeName }}({{{ fromJsonBody }}});

    /// Convenience to create a nullable type from a nullable json object.
    /// Useful when parsing optional fields.
    static {{ nullableTypeName }} maybeFromJson(List<dynamic>? json) {
        if (json == null) {
            return null;
        }
        return {{ typeName }}.fromJson(json);
    }

    List<dynamic> toJson() => {{{ toJsonBody }}};
}
''',
  'schema_empty_object.mustache': '''
{{{ doc_comment }}}@immutable
class {{ typeName }} {
    const {{ typeName }}();

    /// Converts a `Map<String, dynamic>` to {{ typeArticle }} [{{ typeName }}].
    factory {{ typeName }}.fromJson(Map<String, dynamic> _) {
        return const {{ typeName }}();
    }

    /// Convenience to create a nullable type from a nullable json object.
    /// Useful when parsing optional fields.
    static {{ nullableTypeName }} maybeFromJson(Map<String, dynamic>? json) {
        if (json == null) {
            return null;
        }
        return {{ typeName }}.fromJson(json);
    }

    Map<String, dynamic> toJson() => const {};
}
''',
  'schema_enum.mustache': r'''
{{{ doc_comment }}}enum {{ typeName }} {
    {{#enumValues}}
    {{{ enum_value_doc_comment }}}{{ enumValueName }}._({{{ enumValue }}}),
    {{/enumValues}}
    ;

    const {{typeName}}._(this.value);

    /// Creates a {{ typeName }} from a json value.
    factory {{ typeName }}.fromJson({{ valueDartType }} json) {
        return {{ typeName }}.values.firstWhere(
            (value) => value.value == json,
            orElse: () =>
                throw FormatException('Unknown {{ typeName }} value: $json')
        );
    }

    /// Convenience to create a nullable type from a nullable json value.
    /// Useful when parsing optional fields.
    static {{ nullableTypeName }} maybeFromJson({{ valueDartType }}? json) {
        if (json == null) {
            return null;
        }
        return {{ typeName }}.fromJson(json);
    }

    /// The value of the enum.  This is the exact value
    /// from the OpenAPI spec and will be used for network transport.
    final {{ valueDartType }} value;

    /// Converts the enum to its json value.
    {{ valueDartType }} toJson() => value;

    /// Returns the string form of the enum.
    @override
    String toString() => value{{^valueIsString}}.toString(){{/valueIsString}};
}
''',
  'schema_number_newtype.mustache': '''
{{{ doc_comment }}}extension type const {{{ typeName }}}._({{dartType}} value) {
{{#hasValidations}}
    {{ typeName }}(this.value) {
        {{{ validationBody }}}
    }
{{/hasValidations}}
{{^hasValidations}}
    const {{ typeName }}(this.value);
{{/hasValidations}}

    factory {{ typeName }}.fromJson({{jsonType}} json) => {{ typeName }}(json{{jsonToDartCall}});

    /// Convenience to create a nullable type from a nullable json object.
    /// Useful when parsing optional fields.
    static {{ nullableTypeName }} maybeFromJson({{jsonType}}? json) {
        if (json == null) {
            return null;
        }
        return {{ typeName }}.fromJson(json);
    }

    {{dartType}} toJson() => value;
}
''',
  'schema_object.mustache': r'''
{{{ doc_comment }}}{{^mutableModels}}@immutable{{/mutableModels}}
{{#parentSealedTypeName}}final {{/parentSealedTypeName}}class {{ typeName }}{{#parentSealedTypeName}} extends {{ parentSealedTypeName }}{{/parentSealedTypeName}} {
    {{{ constructor_doc_comment }}}{{#canBeConst}}const {{/canBeConst}}{{ typeName }}(
        {{#hasProperties}}
        { {{#requiredConstructorProperties}}{{{ argumentLine }}}, {{/requiredConstructorProperties}}{{#hasAdditionalProperties}}required this.{{additionalPropertiesName}}, {{/hasAdditionalProperties}}{{#optionalConstructorProperties}}{{{ argumentLine }}}, {{/optionalConstructorProperties}} }
        {{/hasProperties}}
    ){{{assignmentsLine}}}{{^hasConstructorValidation}};{{/hasConstructorValidation}}{{#hasConstructorValidation}} {
        {{#constructorValidation}}{{{.}}}
        {{/constructorValidation}}
    }{{/hasConstructorValidation}}

    {{{ from_json_doc_comment }}}factory {{ typeName }}.fromJson({{{fromJsonJsonType}}}
    {{#castFromJsonArg}}
        jsonArg) {
    {{#hasNoJsonProperty}}
        // `jsonArg` appears in the message so the unused-parameter lint
        // stays quiet on types that can't round-trip through JSON.
        throw UnsupportedError(
          '{{ typeName }}: binary field present; '
          'cannot decode from JSON. Input: $jsonArg',
        );
    {{/hasNoJsonProperty}}
    {{^hasNoJsonProperty}}
    final json = jsonArg as Map<String, dynamic>;
    {{/hasNoJsonProperty}}
    {{/castFromJsonArg}}
    {{^castFromJsonArg}}
        json) {
    {{#hasNoJsonProperty}}
        throw UnsupportedError(
          'Cannot decode {{ typeName }} from JSON (binary field present). '
          'Input was: $json',
        );
    {{/hasNoJsonProperty}}
    {{/castFromJsonArg}}
    {{^hasNoJsonProperty}}
        {{#hasProperties}}
        return parseFromJson('{{ typeName }}', json, () => {{ typeName }}(
            {{#storedProperties}}
            {{ dartName }}: {{{ fromJson }}},
            {{/storedProperties}}
            {{#hasAdditionalProperties}}
            {{additionalPropertiesName}}: <String, {{{ valueSchema }}}>{
                for (final entry in json.entries)
                    if (!{{{namedPropertyKeysSet}}}.contains(entry.key))
                        entry.key: {{{ entryValueFromJson }}},
            },
            {{/hasAdditionalProperties}}
        ));
        {{/hasProperties}}
        {{! Every property is a const getter, so the constructor takes no }}
        {{! arguments and the closure is a tearoff written the long way. }}
        {{^hasProperties}}
        return parseFromJson('{{ typeName }}', json, {{ typeName }}.new);
        {{/hasProperties}}
    {{/hasNoJsonProperty}}
    }

    /// Convenience to create a nullable type from a nullable json object.
    /// Useful when parsing optional fields.
    static {{ nullableTypeName }} maybeFromJson(Map<String, dynamic>? json) {
        if (json == null) {
            return null;
        }
        return {{ typeName }}.fromJson(json);
    }

    {{#staticConstants}}
    {{{ doc_comment }}}{{{ declaration }}}
    {{/staticConstants}}
    {{#properties}}{{{ property_doc_comment }}}{{#isConstGetter}}{{{ constGetter }}}{{/isConstGetter}}{{^isConstGetter}}{{{ storageTypeDeclaration }}}{{ dartName }};{{/isConstGetter}}
    {{/properties}}
    {{#hasAdditionalProperties}}
    final Map<String, {{{ valueSchema }}}> {{additionalPropertiesName}};

    /// Indexes this object by JSON key: a key that names a declared property
    /// returns that property's value; any other key reads from
    /// [{{additionalPropertiesName}}]. The return type is the tightest that
    /// covers every named property and the overflow value type.
    {{{ operatorIndexType }}} operator [](String key) => switch (key) {
      {{#properties}}
      {{{ jsonName }}} => {{ dartName }},
      {{/properties}}
      _ => {{additionalPropertiesName}}[key],
    };
    {{/hasAdditionalProperties}}

    {{{ to_json_doc_comment }}}{{#parentSealedTypeName}}@override
    {{/parentSealedTypeName}}Map<String, dynamic> toJson() {
    {{#hasNoJsonProperty}}
        throw UnsupportedError(
          'Cannot encode {{ typeName }} as JSON (binary field present).',
        );
    {{/hasNoJsonProperty}}
    {{^hasNoJsonProperty}}
        return {
            {{#properties}}
            {{{ jsonName }}}: {{#omitWhenNull}}?{{/omitWhenNull}}{{{ toJson }}},
            {{/properties}}
            {{#hasAdditionalProperties}}
            for (final entry in {{additionalPropertiesName}}.entries)
                if (!{{{namedPropertyKeysSet}}}.contains(entry.key))
                    entry.key: {{{ entryValueToJson }}},
            {{/hasAdditionalProperties}}
        };
    {{/hasNoJsonProperty}}
    }

    @override
    int get hashCode =>
        {{#hasOneProperty}}
          {{#storedProperties}}
          {{{ hashCode }}}.hashCode;
          {{/storedProperties}}
          {{#hasAdditionalProperties}}
          mapHash({{additionalPropertiesName}});
          {{/hasAdditionalProperties}}
        {{/hasOneProperty}}
        {{^hasOneProperty}}
        Object.hashAll([
          {{#storedProperties}}
          {{{ hashCode }}},
          {{/storedProperties}}
          {{#hasAdditionalProperties}}
          mapHash({{additionalPropertiesName}}),
          {{/hasAdditionalProperties}}
        ]);
        {{/hasOneProperty}}

    @override
    bool operator ==(Object other) {
        if (identical(this, other)) return true;
        return other is {{ typeName }}
            {{#storedProperties}}
            && {{ equals}}
            {{/storedProperties}}
            {{#hasAdditionalProperties}}
            && mapsEqual({{additionalPropertiesName}}, other.{{additionalPropertiesName}})
            {{/hasAdditionalProperties}}
        ;
    }
}
''',
  'schema_one_of.mustache': r'''
{{#has_discriminator_dispatch}}
{{{ doc_comment }}}sealed class {{ typeName }} {
    const {{ typeName }}();

    factory {{ typeName }}.fromJson(Map<String, dynamic> json) {
        final discriminator = json['{{ discriminatorProperty }}'];
        return switch (discriminator) {
{{#dispatch}}
            {{{ caseLiteral }}} => {{{ caseExpression }}},
{{/dispatch}}
            _ => throw FormatException(
                "Unknown {{ discriminatorProperty }} '$discriminator' for {{ typeName }}",
            ),
        };
    }

    {{> _one_of_maybe_from_json}}

    /// Require all subclasses to implement toJson.
    Map<String, dynamic> toJson();
}

{{#variants}}
{{> _one_of_wrapper}}
{{/variants}}
{{#smooshedVariants}}
{{> schema_object}}
{{/smooshedVariants}}
{{/has_discriminator_dispatch}}
{{#has_shape_dispatch}}
{{{ doc_comment }}}sealed class {{ typeName }} {
    const {{ typeName }}();

    factory {{ typeName }}.fromJson(dynamic json) {
        return switch (json) {
{{#dispatch}}
            final {{{ jsonTestType }}} v => {{{ caseExpression }}},
{{/dispatch}}
            _ => throw FormatException(
                'Unsupported shape for {{ typeName }}: ${json.runtimeType}',
            ),
        };
    }

    {{> _one_of_maybe_from_json}}

    /// Require all subclasses to implement toJson.
    dynamic toJson();
}

{{#variants}}
{{> _one_of_wrapper}}
{{/variants}}
{{#smooshedVariants}}
{{> schema_object}}
{{/smooshedVariants}}
{{/has_shape_dispatch}}
{{#has_hybrid_dispatch}}
{{{ doc_comment }}}sealed class {{ typeName }} {
    const {{ typeName }}();

    factory {{ typeName }}.fromJson(dynamic json) {
        return switch (json) {
{{#shapeArms}}
            final {{{ jsonTestType }}} v => {{{ caseExpression }}},
{{/shapeArms}}
{{#hasMapSubDispatch}}
{{#mapArms}}
            final Map<String, dynamic> v when {{{ predicateTest }}} => {{{ caseExpression }}},
{{/mapArms}}
{{#mapFallback}}
            final Map<String, dynamic> v => {{{ caseExpression }}},
{{/mapFallback}}
{{^mapFallback}}
            final Map<String, dynamic> v => throw FormatException(
                'No variant of {{ typeName }} matched json keys: ${v.keys.toList()}',
            ),
{{/mapFallback}}
{{/hasMapSubDispatch}}
{{#hasListSubDispatch}}
{{#listArms}}
            final List<dynamic> v when {{{ predicateTest }}} => {{{ caseExpression }}},
{{/listArms}}
{{#listFallback}}
            final List<dynamic> v => {{{ caseExpression }}},
{{/listFallback}}
{{^listFallback}}
            List<dynamic> _ => throw const FormatException(
                'No variant of {{ typeName }} matched first list element',
            ),
{{/listFallback}}
{{/hasListSubDispatch}}
            _ => throw FormatException(
                'Unsupported shape for {{ typeName }}: ${json.runtimeType}',
            ),
        };
    }

    {{> _one_of_maybe_from_json}}

    /// Require all subclasses to implement toJson.
    dynamic toJson();
}

{{#variants}}
{{> _one_of_wrapper}}
{{/variants}}
{{#smooshedVariants}}
{{> schema_object}}
{{/smooshedVariants}}
{{/has_hybrid_dispatch}}
{{#has_predicate_dispatch}}
{{{ doc_comment }}}sealed class {{ typeName }} {
    const {{ typeName }}();

    factory {{ typeName }}.fromJson({{{ factoryParamType }}} json) {
{{#preamble}}
        {{ line }}
{{/preamble}}
{{#dispatch}}
        if ({{{ predicateTest }}}) {
            return {{{ caseExpression }}};
        }
{{/dispatch}}
{{#fallback}}
        return {{{ caseExpression }}};
{{/fallback}}
{{^fallback}}
        throw FormatException(
            '{{{ throwMessage }}}',
        );
{{/fallback}}
    }

    {{> _one_of_maybe_from_json}}

    /// Require all subclasses to implement toJson.
    {{{ toJsonReturnType }}} toJson();
}

{{#variants}}
{{> _one_of_wrapper}}
{{/variants}}
{{#smooshedVariants}}
{{> schema_object}}
{{/smooshedVariants}}
{{/has_predicate_dispatch}}
{{#no_dispatch}}
{{{ doc_comment }}}sealed class {{ typeName }} {
    static {{ typeName }} fromJson(dynamic jsonArg) {
        // Determine which schema to use based on the json.
        // TODO(eseidel): Implement this.
        throw UnimplementedError('{{ typeName }}.fromJson');
    }

    {{> _one_of_maybe_from_json}}

    /// Require all subclasses to implement toJson.
    dynamic toJson();
}
{{/no_dispatch}}
''',
  'schema_oneof_round_trip_test.mustache': '''
// GENERATED — do not hand-edit.
{{#imports}}import '{{{path}}}';
{{/imports}}

void main() {
  group('{{{ typeName }}}', () {
{{#variants}}
    test('{{{ variantTypeName }}} round-trips via maybeFromJson/toJson', () {
      {{#exampleIsConst}}const{{/exampleIsConst}}{{^exampleIsConst}}final{{/exampleIsConst}} instance = {{{ exampleValue }}};
      final parsed = {{{ variantTypeName }}}.maybeFromJson(instance.toJson())!;
      expect(parsed, equals(instance));
      expect(parsed.hashCode, equals(instance.hashCode));
    });

{{/variants}}
    test('maybeFromJson returns null on null input', () {
      expect({{{ typeName }}}.maybeFromJson(null), isNull);
    });
  });
}
''',
  'schema_pod_newtype.mustache': '''
{{#isBoolPod}}// `avoid_positional_boolean_parameters` is correct for user-facing
// APIs but wrong for a newtype wrapper — the type name is the
// disambiguation. Suppress file-locally.
// ignore_for_file: avoid_positional_boolean_parameters

{{/isBoolPod}}{{{ doc_comment }}}extension type const {{{ typeName }}}._({{{ dartType }}} value) {
    const {{ typeName }}(this.value);

    factory {{ typeName }}.fromJson({{{ jsonType }}} json) => {{ typeName }}({{{ fromJsonBody }}});

    /// Convenience to create a nullable type from a nullable json object.
    /// Useful when parsing optional fields.
    static {{ nullableTypeName }} maybeFromJson({{{ jsonType }}}? json) {
        if (json == null) {
            return null;
        }
        return {{ typeName }}.fromJson(json);
    }

    {{{ jsonType }}} toJson() => {{{ toJsonBody }}};
}
''',
  'schema_round_trip_test.mustache': '''
// GENERATED — do not hand-edit.
{{#imports}}import '{{{path}}}';
{{/imports}}

void main() {
  group('{{{ typeName }}}', () {
    test('round-trips via maybeFromJson/toJson', () {
      {{#exampleIsConst}}const{{/exampleIsConst}}{{^exampleIsConst}}final{{/exampleIsConst}} instance = {{{ exampleValue }}};
      final parsed = {{{ typeName }}}.maybeFromJson(instance.toJson())!;
{{#roundTripByJson}}
      expect(parsed.toJson(), equals(instance.toJson()));
{{/roundTripByJson}}
{{^roundTripByJson}}
      expect(parsed, equals(instance));
      expect(parsed.hashCode, equals(instance.hashCode));
{{/roundTripByJson}}
    });

    test('maybeFromJson returns null on null input', () {
      expect({{{ typeName }}}.maybeFromJson(null), isNull);
    });
{{#invalidJsonExample}}

    test('maybeFromJson throws FormatException on invalid input', () {
      expect(
        () => {{{ typeName }}}.maybeFromJson({{{ invalidJsonExample }}}),
        throwsFormatException,
      );
    });
{{/invalidJsonExample}}
{{#isEnum}}

    test('toString matches toJson for every value', () {
      for (final value in {{{ typeName }}}.values) {
        expect(value.toString(), equals({{{ toJsonAsString }}}));
      }
    });

    test('fromJson round-trips every value', () {
      for (final value in {{{ typeName }}}.values) {
        expect({{{ typeName }}}.fromJson(value.toJson()), equals(value));
      }
    });
{{/isEnum}}
  });
}
''',
  'schema_string_newtype.mustache': '''
{{{ doc_comment }}}extension type const {{{ typeName }}}._(String value) {
{{#hasValidations}}
    {{ typeName }}(this.value) {
        {{{ validationBody }}}
    }
{{/hasValidations}}
{{^hasValidations}}
    const {{ typeName }}(this.value);
{{/hasValidations}}

    factory {{ typeName }}.fromJson(String json) => {{ typeName }}(json);

    /// Convenience to create a nullable type from a nullable json object.
    /// Useful when parsing optional fields.
    static {{ nullableTypeName }} maybeFromJson(String? json) {
        if (json == null) {
            return null;
        }
        return {{ typeName }}.fromJson(json);
    }

    String toJson() => value;
}
''',
};
