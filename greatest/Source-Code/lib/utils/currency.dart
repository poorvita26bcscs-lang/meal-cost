String currencySymbol(String code) => switch (code) {
  'EUR' => '€',
  'GBP' => '£',
  'INR' => '₹',
  'CAD' => 'CA\$',
  'AUD' => 'A\$',
  _ => '\$',
};

String formatCurrency(String code, double amount) =>
    '${currencySymbol(code)}${amount.toStringAsFixed(2)}';
