class VietQrService {
  /// Tạo URL hình ảnh mã VietQR tự động dựa trên thông tin ngân hàng và số tiền
  static String generateQrUrl({
    String bankId = 'MB',
    String accountNo = '0332282952',
    String accountName = 'TRANG HAI AN',
    required double amount,
    required String addInfo,
    String template = 'compact2',
  }) {
    final sanitizedInfo = Uri.encodeComponent(addInfo);
    final sanitizedName = Uri.encodeComponent(accountName);
    return 'https://img.vietqr.io/image/$bankId-$accountNo-$template.png?amount=${amount.toInt()}&addInfo=$sanitizedInfo&accountName=$sanitizedName';
  }
}

