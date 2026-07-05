import '../models/bill_model.dart';

abstract class BillRepository {
  Future<List<BillModel>> getBills();
  Future<BillModel?> getBillById(String id);
  Future<void> insertBill(BillModel item);
  Future<void> updateBill(BillModel item);
  Future<void> deleteBill(String id);
}
