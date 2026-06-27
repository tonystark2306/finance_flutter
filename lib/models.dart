// Data models mirroring packages/shared (Zod schemas) from the React app.
// Amounts are integer VND đồng — never floats for money.

class Me {
  final String id;
  final String name;
  final String email;
  final String? image;
  final String baseCurrency;

  Me({
    required this.id,
    required this.name,
    required this.email,
    this.image,
    required this.baseCurrency,
  });

  factory Me.fromJson(Map<String, dynamic> j) => Me(
        id: j['id'] as String,
        name: (j['name'] ?? '') as String,
        email: (j['email'] ?? '') as String,
        image: j['image'] as String?,
        baseCurrency: (j['baseCurrency'] ?? 'VND') as String,
      );
}

class Category {
  final String id;
  final String name;
  final String type; // income | expense
  final String? icon;
  final String? color;
  final bool isDefault;

  Category({
    required this.id,
    required this.name,
    required this.type,
    this.icon,
    this.color,
    required this.isDefault,
  });

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: j['id'] as String,
        name: j['name'] as String,
        type: j['type'] as String,
        icon: j['icon'] as String?,
        color: j['color'] as String?,
        isDefault: (j['isDefault'] ?? false) as bool,
      );
}

class TxCategoryRef {
  final String id;
  final String name;
  final String? icon;
  final String? color;
  TxCategoryRef({required this.id, required this.name, this.icon, this.color});

  factory TxCategoryRef.fromJson(Map<String, dynamic> j) => TxCategoryRef(
        id: j['id'] as String,
        name: j['name'] as String,
        icon: j['icon'] as String?,
        color: j['color'] as String?,
      );
}

class TransactionWithCategory {
  final String id;
  final String? categoryId;
  final String type; // income | expense
  final int amount;
  final String? note;
  final String? receiptUrl;
  final int occurredAt; // epoch ms
  final int createdAt;
  final int updatedAt;
  final TxCategoryRef? category;

  TransactionWithCategory({
    required this.id,
    this.categoryId,
    required this.type,
    required this.amount,
    this.note,
    this.receiptUrl,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    this.category,
  });

  bool get isIncome => type == 'income';

  factory TransactionWithCategory.fromJson(Map<String, dynamic> j) =>
      TransactionWithCategory(
        id: j['id'] as String,
        categoryId: j['categoryId'] as String?,
        type: j['type'] as String,
        amount: (j['amount'] as num).toInt(),
        note: j['note'] as String?,
        receiptUrl: j['receiptUrl'] as String?,
        occurredAt: (j['occurredAt'] as num).toInt(),
        createdAt: (j['createdAt'] as num).toInt(),
        updatedAt: (j['updatedAt'] as num).toInt(),
        category: j['category'] == null
            ? null
            : TxCategoryRef.fromJson(j['category'] as Map<String, dynamic>),
      );
}

class Paginated<T> {
  final List<T> items;
  final int page;
  final int limit;
  final int total;
  final bool hasMore;
  Paginated({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.hasMore,
  });

  factory Paginated.fromJson(
    Map<String, dynamic> j,
    T Function(Map<String, dynamic>) fromItem,
  ) =>
      Paginated(
        items: (j['items'] as List)
            .map((e) => fromItem(e as Map<String, dynamic>))
            .toList(),
        page: (j['page'] as num).toInt(),
        limit: (j['limit'] as num).toInt(),
        total: (j['total'] as num).toInt(),
        hasMore: (j['hasMore'] ?? false) as bool,
      );
}

class Goal {
  final String id;
  final String name;
  final int targetAmount;
  final int savedAmount;
  final int? deadline;
  final String? icon;
  final String? color;
  final String status; // active | completed

  Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
    this.deadline,
    this.icon,
    this.color,
    required this.status,
  });

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
        id: j['id'] as String,
        name: j['name'] as String,
        targetAmount: (j['targetAmount'] as num).toInt(),
        savedAmount: (j['savedAmount'] as num).toInt(),
        deadline: j['deadline'] == null ? null : (j['deadline'] as num).toInt(),
        icon: j['icon'] as String?,
        color: j['color'] as String?,
        status: j['status'] as String,
      );
}

class BudgetWithUsage {
  final String id;
  final String? categoryId;
  final int amount;
  final String period; // monthly | weekly
  final int startDate;
  final int spent;
  final int remaining;
  final num percent;
  final TxCategoryRef? category;

  BudgetWithUsage({
    required this.id,
    this.categoryId,
    required this.amount,
    required this.period,
    required this.startDate,
    required this.spent,
    required this.remaining,
    required this.percent,
    this.category,
  });

  factory BudgetWithUsage.fromJson(Map<String, dynamic> j) => BudgetWithUsage(
        id: j['id'] as String,
        categoryId: j['categoryId'] as String?,
        amount: (j['amount'] as num).toInt(),
        period: j['period'] as String,
        startDate: (j['startDate'] as num).toInt(),
        spent: (j['spent'] as num).toInt(),
        remaining: (j['remaining'] as num).toInt(),
        percent: j['percent'] as num,
        category: j['category'] == null
            ? null
            : TxCategoryRef.fromJson(j['category'] as Map<String, dynamic>),
      );
}

class Summary {
  final String period;
  final int from;
  final int to;
  final int income;
  final int expense;
  final int balance;
  Summary({
    required this.period,
    required this.from,
    required this.to,
    required this.income,
    required this.expense,
    required this.balance,
  });

  factory Summary.fromJson(Map<String, dynamic> j) => Summary(
        period: j['period'] as String,
        from: (j['from'] as num).toInt(),
        to: (j['to'] as num).toInt(),
        income: (j['income'] as num).toInt(),
        expense: (j['expense'] as num).toInt(),
        balance: (j['balance'] as num).toInt(),
      );
}

class ByCategorySlice {
  final String? categoryId;
  final String name;
  final String? color;
  final int total;
  ByCategorySlice({
    this.categoryId,
    required this.name,
    this.color,
    required this.total,
  });

  factory ByCategorySlice.fromJson(Map<String, dynamic> j) => ByCategorySlice(
        categoryId: j['categoryId'] as String?,
        name: j['name'] as String,
        color: j['color'] as String?,
        total: (j['total'] as num).toInt(),
      );
}

class ByCategoryResult {
  final String type;
  final int total;
  final List<ByCategorySlice> slices;
  ByCategoryResult({
    required this.type,
    required this.total,
    required this.slices,
  });

  factory ByCategoryResult.fromJson(Map<String, dynamic> j) => ByCategoryResult(
        type: j['type'] as String,
        total: (j['total'] as num).toInt(),
        slices: (j['slices'] as List)
            .map((e) => ByCategorySlice.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class TrendPoint {
  final int bucket;
  final String label;
  final int income;
  final int expense;
  TrendPoint({
    required this.bucket,
    required this.label,
    required this.income,
    required this.expense,
  });

  factory TrendPoint.fromJson(Map<String, dynamic> j) => TrendPoint(
        bucket: (j['bucket'] as num).toInt(),
        label: j['label'] as String,
        income: (j['income'] as num).toInt(),
        expense: (j['expense'] as num).toInt(),
      );
}

class TrendResult {
  final String interval;
  final List<TrendPoint> points;
  TrendResult({required this.interval, required this.points});

  factory TrendResult.fromJson(Map<String, dynamic> j) => TrendResult(
        interval: j['interval'] as String,
        points: (j['points'] as List)
            .map((e) => TrendPoint.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
