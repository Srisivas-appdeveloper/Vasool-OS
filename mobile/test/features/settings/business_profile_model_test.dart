import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/settings/data/models/business_profile_model.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';

void main() {
  test('round-trips every field through JSON', () {
    final BusinessProfile original = BusinessProfile.defaultProfile.copyWith(
      id: 'biz-1',
      businessName: 'Test Traders',
      city: 'Chennai',
      state: 'Tamil Nadu',
      country: 'India',
      pinCode: '600001',
      logoPath: '/path/to/logo.png',
      businessType: BusinessType.moneyLending,
      collectionFrequency: CollectionType.weekly,
      workingDays: const <int>{DateTime.monday, DateTime.friday},
      createdAt: DateTime.utc(2026, 1, 15),
      updatedAt: DateTime.utc(2026, 2),
      registeredAppVersion: '1.2.3',
    );

    final Map<String, dynamic> json = BusinessProfileModel.fromEntity(
      original,
    ).toJson();
    final BusinessProfileModel restored = BusinessProfileModel.fromJson(json);

    expect(restored.toJson(), json);
    expect(restored.businessName, original.businessName);
    expect(restored.city, original.city);
    expect(restored.logoPath, original.logoPath);
    expect(restored.businessType, original.businessType);
    expect(restored.collectionFrequency, original.collectionFrequency);
    expect(restored.workingDays, original.workingDays);
    expect(restored.createdAt, original.createdAt);
    expect(restored.updatedAt, original.updatedAt);
    expect(restored.registeredAppVersion, original.registeredAppVersion);
  });

  test('legacy JSON missing the new fields falls back to sane defaults', () {
    final Map<String, dynamic> legacyJson = <String, dynamic>{
      'businessName': 'Legacy Business',
      'gstNumber': 'GST123',
      'address': '1 Old Road',
      'phone': '9876543210',
      'email': 'legacy@example.com',
      'currency': 'INR (₹)',
      'timeZone': 'Asia/Kolkata (IST)',
      'dateFormat': 'DD/MM/YYYY',
      'branches': <String>['Main'],
    };

    final BusinessProfileModel restored = BusinessProfileModel.fromJson(
      legacyJson,
    );

    expect(restored.businessName, 'Legacy Business');
    expect(restored.id, BusinessProfile.defaultProfile.id);
    expect(restored.city, BusinessProfile.defaultProfile.city);
    expect(restored.logoPath, isNull);
    expect(restored.businessType, BusinessProfile.defaultProfile.businessType);
    expect(
      restored.collectionFrequency,
      BusinessProfile.defaultProfile.collectionFrequency,
    );
    expect(restored.workingDays, BusinessProfile.defaultProfile.workingDays);
  });
}
