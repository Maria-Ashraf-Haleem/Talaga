import 'package:cloud_firestore/cloud_firestore.dart';

typedef JsonMap = Map<String, dynamic>;
typedef HomeDoc = DocumentSnapshot<JsonMap>;
typedef HomeQuery = QuerySnapshot<JsonMap>;

class HouseholdRepository {
  static final HouseholdRepository instance = HouseholdRepository._internal();
  HouseholdRepository._internal();

  Future<JsonMap> createHousehold(String homeName) async {
    return {'homeName': homeName, 'inviteCode': 'TALAGA'};
  }

  Future<void> joinHouseholdByCode(String code) async {}

  Stream<HomeDoc>? getCurrentHouseholdStream() {
    return null;
  }

  Stream<HomeQuery>? getHouseholdMembersStream() {
    return null;
  }
}