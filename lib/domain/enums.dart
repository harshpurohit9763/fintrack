/// Stored by name in the database: do not rename values.
enum LoanCategory { home, topUp, car, education, personal, creditCard, gold, other }

enum InterestMethod { reducing, flat }

enum InterestRest { monthly, daily }

enum LoanEventType { rateChange, prepayment, correction }

/// What the lender did to the loan when a rate change or prepayment happened.
enum EmiEffect { changeTenure, changeEmi, customEmi }

enum EmiStatus { paid, paidLate, overdue, pending, upcoming }

enum EmiVintage { unchanged, old, current }

enum EntryKind { expense, income }

enum PaymentMode { upi, cash, debitCard, creditCard, netBanking, other }

enum IouKind { lent, borrowed }

enum AssetType { property, gold, fixedDeposit, mutualFund, stocks, vehicle, other }
