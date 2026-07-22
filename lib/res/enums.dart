import 'package:bouncer_qr_app/utilities/utilities.dart';

enum SignupTypes { normalLogin, facebook, google, apple }

String getSignUpTypeValue({required SignupTypes logInTypes}) {
  switch (logInTypes) {
    case SignupTypes.normalLogin:
      return '1';
    case SignupTypes.facebook:
      return '2';
    case SignupTypes.google:
      return '3';
    case SignupTypes.apple:
      return '4';
  }
}

enum IsAdmin { yes, no }

int getIsAdminValue({required IsAdmin isAdmin}) {
  switch (isAdmin) {
    case IsAdmin.yes:
      return 1;
    case IsAdmin.no:
      return 0;
  }
}

enum CustomPhoneFieldFor { login, signUp }

enum AuthType { login, signup, changeNumber, socail }

enum SocialAuthType { google, apple, facebook }

int getTrigger(AuthType authType) {
  switch (authType) {
    case AuthType.login:
      return 2;
    case AuthType.signup:
      return 1;
    case AuthType.changeNumber:
      return 3;
    case AuthType.socail:
      return 4;
  }
}

enum ChangeType { email, userName, phoneNumber }

enum SendVerificationCodeFor { register, login, changeNumber }

enum LoginTypesForLogin { otpLogin, facebook, google, email, username, apple }

String getLogInTypeValue({required LoginTypesForLogin logInTypes}) {
  switch (logInTypes) {
    case LoginTypesForLogin.otpLogin:
      return '1';
    case LoginTypesForLogin.facebook:
      return '2';
    case LoginTypesForLogin.google:
      return '3';
    case LoginTypesForLogin.email:
      return '4';
    case LoginTypesForLogin.username:
      return '5';
    case LoginTypesForLogin.apple:
      return '6';
  }
}

enum ImageType { asset, svg, file, network }

enum ApiRequestType { get, post, put, patch, delete }

enum SavedValueDataType { string, int, double, bool, stringList, map }

enum TransactionType { all, credited, debited, pending }

enum AssetFetchType {
  active(TranslatedStrings.active),
  sold(TranslatedStrings.sold),
  exchanged(TranslatedStrings.exchange),
  expired(TranslatedStrings.expired);

  factory AssetFetchType.fromString(String data) =>
      {
        AssetFetchType.active.value: AssetFetchType.active,
        AssetFetchType.sold.value: AssetFetchType.sold,
        AssetFetchType.exchanged.value: AssetFetchType.exchanged,
        AssetFetchType.expired.value: AssetFetchType.expired,
      }[data] ??
      AssetFetchType.active;

  const AssetFetchType(this.value);
  final String value;
}

enum PaymentTypes {
  paymentElement('PAYMENT_ELEMENT'),
  wallet('WALLET'),
  cod('COD');

  factory PaymentTypes.fromString(String data) =>
      {
        PaymentTypes.paymentElement.value: PaymentTypes.paymentElement,
        PaymentTypes.wallet.value: PaymentTypes.wallet,
        PaymentTypes.cod.value: PaymentTypes.cod,
      }[data] ??
      PaymentTypes.cod;

  const PaymentTypes(this.value);
  final String value;
}

enum OrderType {
  paymentEscrowed('PAYMENT ESCROWED'),
  exchangeCompeletd('EXCHANGE COMPLETED'),
  purchased('PURCHASED'),
  subscriptionPurchased('SUBSCRIPTION_PURCHASED');

  factory OrderType.fromString(String data) =>
      {
        OrderType.paymentEscrowed.value: OrderType.paymentEscrowed,
        OrderType.exchangeCompeletd.value: OrderType.exchangeCompeletd,
        OrderType.purchased.value: OrderType.purchased,
        OrderType.subscriptionPurchased.value: OrderType.subscriptionPurchased,
      }[data] ??
      OrderType.purchased;

  const OrderType(this.value);
  final String value;
}

enum ProductType {
  productTypePlans('PLAN'),
  productTypeBumps('BUMPS PLAN'),
  productTypeSubscriptions('SUBSCRIPTION_PURCHASED'),
  MetaDataPlanTypeFeatured('Listing High-light'),
  MetaDataPlanTypeHighlight('urgent for highlight plan');

  factory ProductType.fromString(String data) =>
      {
        ProductType.productTypePlans.value: ProductType.productTypePlans,
        ProductType.productTypeBumps.value: ProductType.productTypeBumps,
        ProductType.productTypeSubscriptions.value:
            ProductType.productTypeSubscriptions,
        ProductType.MetaDataPlanTypeFeatured.value:
            ProductType.MetaDataPlanTypeFeatured,
        ProductType.MetaDataPlanTypeHighlight.value:
            ProductType.MetaDataPlanTypeHighlight,
      }[data] ??
      ProductType.productTypePlans;

  const ProductType(this.value);
  final String value;
}

enum PaymentMethod { wallet, card, cashOnDelivery }

enum ContactsStatus { initial, loading, loaded, error }

enum UserType {
  all('ALL'),
  buyer('BUYER'),
  seller('SELLER');

  factory UserType.fromString(String data) =>
      {
        UserType.all.value: UserType.all,
        UserType.buyer.value: UserType.buyer,
        UserType.seller.value: UserType.seller,
      }[data] ??
      UserType.all;

  const UserType(this.value);
  final String value;
}

enum TimeFrame { week, month, year }

enum ReviewSortType {
  newest(1, 'Newest'),
  oldest(2, 'Oldest'),
  highestRating(3, 'Highest Rating'),
  lowestRating(4, 'Lowest Rating');

  const ReviewSortType(this.value, this.label);

  final int value;
  final String label;
}

enum ErrorViewType { none, dialog, snackBar, toast, bottomSheet }

enum ReportType {
  users('users'),
  assets('asset');

  factory ReportType.fromString(String data) =>
      {
        ReportType.users.value: ReportType.users,
        ReportType.assets.value: ReportType.assets,
      }[data] ??
      ReportType.users;

  const ReportType(this.value);
  final String value;
}

enum AssetCondition {
  newAsset('New'),
  usedAsset('Used');

  factory AssetCondition.fromString(String data) =>
      {
        AssetCondition.newAsset.value: AssetCondition.newAsset,
        AssetCondition.usedAsset.value: AssetCondition.usedAsset,
      }[data] ??
      AssetCondition.newAsset;

  const AssetCondition(this.value);
  final String value;
}

enum FilterTypeCondition {
  year,
  hoursOrMileage,
  mileageKmpl,
  engineCapacity,
  condition,
}

enum ShippingType {
  automatically('Auto'),
  manually('Manually');

  factory ShippingType.fromString(String data) =>
      {
        ShippingType.automatically.value: ShippingType.automatically,
        ShippingType.manually.value: ShippingType.manually,
      }[data] ??
      ShippingType.automatically;

  const ShippingType(this.value);
  final String value;
}

enum PaymentType {
  paymentElement('PAYMENT_ELEMENT'),
  wallet('WALLET'),
  cod('COD');

  const PaymentType(this.value);
  final String value;
}

enum PlanPurchaseType {
  bumps('BUMPS'),
  push('STORE');

  const PlanPurchaseType(this.value);
  final String value;
}
