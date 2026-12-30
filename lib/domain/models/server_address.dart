sealed class AddressException implements Exception {
  const AddressException();
}

final class InvalidAddress extends AddressException {
  const InvalidAddress();
}

final class IncompatibleAddress extends AddressException {
  const IncompatibleAddress();
}

final class InsecureAddress extends AddressException {
  const InsecureAddress();
}

String parseServerAddress(String input) {
  final uri = Uri.tryParse(input.trim().replaceAll(RegExp(r'/+$'), ''));
  if (uri == null ||
      !const {'http', 'https'}.contains(uri.scheme) ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment) {
    throw const InvalidAddress();
  }
  if (uri.scheme == 'http' && !_isLocalHost(uri.host)) {
    throw const InsecureAddress();
  }
  return uri.toString();
}

bool _isLocalHost(String host) {
  if (host == 'localhost' ||
      host.endsWith('.localhost') ||
      host.endsWith('.local')) {
    return true;
  }
  try {
    return host.contains(':')
        ? _isLocalIPv6(Uri.parseIPv6Address(host))
        : _isLocalIPv4(Uri.parseIPv4Address(host));
  } on FormatException {
    return false;
  }
}

bool _isLocalIPv4(List<int> bytes) => switch (bytes) {
  [127 || 10, _, _, _] || [192, 168, _, _] || [169, 254, _, _] => true,
  [172, final second, _, _] => second >= 16 && second <= 31,
  _ => false,
};

bool _isLocalIPv6(List<int> bytes) {
  final isLoopback =
      bytes.take(15).every((byte) => byte == 0) && bytes.last == 1;
  final isUniqueLocal = bytes.first & 0xfe == 0xfc;
  final isLinkLocal = bytes.first == 0xfe && bytes[1] & 0xc0 == 0x80;
  return isLoopback || isUniqueLocal || isLinkLocal;
}
