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

enum GoalKind { emergency, saving }

enum PaperKind { loan, insurance, warranty, bill, identity, other }

/// What the user decided about one line of a bank statement.
enum StatementRowState { added, counted, left }

enum AssetType { property, gold, fixedDeposit, mutualFund, stocks, vehicle, other }

/// Why a statement file could not be read.
enum StatementProblem { password, wrongPassword, scanned, noTable, broken }

/// What a person chose to put into their family file.
enum FamilyPart { loans, months, worth }

/// The full model answers in its own words. The small one, for phones with
/// 4 to 6 GB, only finds which question was meant.
enum AiSize { full, small }
