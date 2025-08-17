enum PermissionResult { granted, deniedTemporarily, deniedPermanently }

String normalizePhoneNumber(String raw) {
  String cleaned = raw.replaceAll(RegExp(r'[^\d+]'), '');

  if (cleaned.startsWith('00')) {
    cleaned = '+${cleaned.substring(2)}';
  }

  if (cleaned.startsWith('0') && !cleaned.startsWith('+')) {
    cleaned = cleaned.substring(1);
  }

  if (!cleaned.startsWith('+')) {
    cleaned = '+91$cleaned';
  }

  return cleaned;
}