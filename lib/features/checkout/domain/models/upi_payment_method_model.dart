class UpiPaymentMethodModel {
  final int id;
  final String methodName;
  final String upiId;
  final String merchantName;
  final String instructions;
  final List<CustomerInput> customerInputs;

  UpiPaymentMethodModel({
    required this.id,
    required this.methodName,
    required this.upiId,
    required this.merchantName,
    required this.instructions,
    required this.customerInputs,
  });

  factory UpiPaymentMethodModel.fromJson(Map<String, dynamic> json) {
    List<CustomerInput> inputs = [];
    if (json['customer_inputs'] != null) {
      inputs = (json['customer_inputs'] as List)
          .map((input) => CustomerInput.fromJson(input))
          .toList();
    }

    return UpiPaymentMethodModel(
      id: json['id'],
      methodName: json['method_name'] ?? '',
      upiId: json['upi_id'] ?? '',
      merchantName: json['merchant_name'] ?? '',
      instructions: json['instructions'] ?? '',
      customerInputs: inputs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'method_name': methodName,
      'upi_id': upiId,
      'merchant_name': merchantName,
      'instructions': instructions,
      'customer_inputs': customerInputs.map((input) => input.toJson()).toList(),
    };
  }
}

class CustomerInput {
  final String inputName;
  final String inputData;

  CustomerInput({
    required this.inputName,
    required this.inputData,
  });

  factory CustomerInput.fromJson(Map<String, dynamic> json) {
    return CustomerInput(
      inputName: json['input_name'] ?? '',
      inputData: json['input_data'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'input_name': inputName,
      'input_data': inputData,
    };
  }
}

class UpiPaymentResponse {
  final bool success;
  final List<UpiPaymentMethodModel> methods;

  UpiPaymentResponse({
    required this.success,
    required this.methods,
  });

  factory UpiPaymentResponse.fromJson(Map<String, dynamic> json) {
    List<UpiPaymentMethodModel> methodsList = [];
    if (json['methods'] != null) {
      methodsList = (json['methods'] as List)
          .map((method) => UpiPaymentMethodModel.fromJson(method))
          .toList();
    }

    return UpiPaymentResponse(
      success: json['success'] ?? false,
      methods: methodsList,
    );
  }
} 