class BankInfo {
  const BankInfo(this.name, this.vaPrefix, this.appName);

  final String name;
  final String vaPrefix; // awalan nomor virtual account
  final String appName; // nama aplikasi mobile banking
}

const banks = [
  BankInfo('BCA', '8800', 'm-BCA'),
  BankInfo('BRI', '8881', 'BRImo'),
  BankInfo('Mandiri', '8890', "Livin'"),
  BankInfo('BNI', '8808', 'BNI Mobile'),
];

const ewallets = ['GoPay', 'OVO', 'DANA', 'ShopeePay'];

BankInfo bankByName(String? name) =>
    banks.where((b) => b.name == name).firstOrNull ?? banks.first;
