class Orders {
  List<OrderModelbeta>? data;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;

  Orders(
      {this.data, this.currentPage, this.lastPage, this.perPage, this.total});

  Orders.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <OrderModelbeta>[];
      json['data'].forEach((v) {
        data!.add(OrderModelbeta.fromJson(v));
      });
    }
    currentPage = json['current_page'];
    lastPage = json['last_page'];
    perPage = json['per_page'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['current_page'] = currentPage;
    data['last_page'] = lastPage;
    data['per_page'] = perPage;
    data['total'] = total;
    return data;
  }
}

class OrderModelbeta {
  int? id;
  String? title;
  String? status;
  String? approvedDate;
  String? provider;
  String? Client;
  String? startDate;
  String? endDate;
  String? price;
  List<SubServiceModel>? subServices;

  OrderModelbeta(
      {this.id,
      this.title,
      this.Client,
      this.status,
      this.approvedDate,
      this.provider,
      this.startDate,
      this.endDate,
      this.price,
      this.subServices});

  OrderModelbeta.fromJson(Map<String, dynamic> json) {
    print(json);
    id = json['id'];
    Client = json['customer']['full_name'];
    title = json['title'];
    status = json['status'];
    approvedDate = json['approved_date'];
    provider = json['provider'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    price = json['price'];

    if (json['sub_services'] != null) {
      subServices ??= []; // Initialize if null
      for (var subService in json['sub_services']) {
        subServices!.add(SubServiceModel.fromJson(subService));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['status'] = status;
    data['approved_date'] = approvedDate;
    data['provider'] = provider;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['price'] = price;
    if (subServices != null) {
      data['sub_services'] = subServices!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SubServiceModel {
  int? id;
  String? title;
  String? description;
  String? status;
  String? price;
  String? category;

  SubServiceModel(
      {this.id,
      this.title,
      this.description,
      this.status,
      this.price,
      this.category});

  SubServiceModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    status = json['status'];
    price = json['price'].toString();
    category = json['category'] != null ? json['category']['name'] : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['status'] = status;
    data['price'] = price;
    data['category'] = category;
    return data;
  }
}
