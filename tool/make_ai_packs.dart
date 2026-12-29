// Puts the AI models into the packs Google Play delivers. A pack may hold
// 1.5 GB at most, so the big model is cut in two and joined on the phone.
//
//   dart run tool/make_ai_packs.dart <gemma file> [small model file]
import 'dart:io';

const most = 1450000000;

Future<void> part(File from, int start, int end, String pack) async {
  final to = File('android/$pack/src/main/assets/$pack.bin')..createSync(recursive: true);
  await from.openRead(start, end).pipe(to.openWrite());
  stdout.writeln('$pack: ${to.lengthSync()} bytes');
}

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('Give the Gemma file, and the small model file if you have one.');
    exit(64);
  }
  final big = File(args[0]), size = big.lengthSync();
  if (size > 2 * most) {
    stderr.writeln('This file needs more than two packs.');
    exit(65);
  }
  await part(big, 0, most, 'ai_model_a');
  await part(big, most, size, 'ai_model_b');
  if (args.length > 1) await part(File(args[1]), 0, File(args[1]).lengthSync(), 'ai_model_small');
}
