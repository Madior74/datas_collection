import 'dart:io';

import 'package:datas_collection/features/reunions/data/models/reunion_model.dart';
import 'package:datas_collection/features/reunions/data/models/type_reunion.dart';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

class ExportService {
  List<int> exportToExcel({
    required List<ReunionModel> reunions,
    required Map<String, int> presenceCounts,
    required Map<String, double> epargneTotals,
    required Map<String, double> creditTotals,
    Map<String, int> abandonCounts = const {},
    bool includePresence = true,
  }) {
    final excel = Excel.createExcel();
    final sheet = excel['Reunions'];
    print("donnees  réunionsreçues :$reunions");
    print("donnees  presenceCounts :$presenceCounts");
    print("donnees  epargneTotals :$epargneTotals");

    final headers = <String>[
      'Groupe ID',
      'Nom groupe',
      'Cycle ID',
      'Cluster',
      'Email utilisateur',
      'Type',
      'Date réunion',
      'Mois',
      'Description',
      'Date création réunion',
      'Date création groupe',
      if (includePresence) 'Nombre présents',
      'Montant épargne (FCFA)',
      'Montant crédits (FCFA)',
      'Nombre abandons',
    ];

    // Helper to set a cell by column/row index instead of sheet.row(...)
    void setCellAt(int col, int row, dynamic value, {CellStyle? style}) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
      );
      cell.value = value;
      if (style != null) cell.cellStyle = style;
    }

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: '#1a1a2e',
      fontColorHex: '#ffffff',
    );

    for (int i = 0; i < headers.length; i++) {
      setCellAt(i, 0, headers[i], style: headerStyle);
    }

    for (int i = 0; i < reunions.length; i++) {
      final reunion = reunions[i];
      final rowIndex = i + 1;
      var col = 0;

      void setCell(dynamic value) {
        setCellAt(col, rowIndex, value);
        col++;
      }

      setCell(reunion.groupeId);
      setCell(reunion.nomGroupe);
      setCell(reunion.cycleId);
      setCell(reunion.userCluster);
      setCell(reunion.userEmail);
      setCell(reunion.type.name);
      setCell(_formatDate(reunion.date));
      setCell(
        '${reunion.date.month.toString().padLeft(2, '0')}/${reunion.date.year}',
      );
      setCell(reunion.description);
      setCell(_formatDate(reunion.createdAt));
      setCell(_formatDate(reunion.dateCreationGroupe));

      if (includePresence) {
        setCell(presenceCounts[reunion.id] ?? 0);
      }

      final epargne = reunion.type == TypeReunion.epargne
          ? (epargneTotals[reunion.id] ?? 0)
          : 0.0;
      final credit = reunion.type == TypeReunion.credit
          ? (creditTotals[reunion.id] ?? 0)
          : 0.0;

      setCell(epargne);
      setCell(credit);
      setCell(abandonCounts[reunion.id] ?? 0);
    }

    for (int c = 0; c < headers.length; c++) {
      int maxLen = headers[c].length;
      for (int r = 1; r <= reunions.length; r++) {
        final cellValue = sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r))
            .value;
        final val = cellValue?.toString() ?? '';
        if (val.length > maxLen) maxLen = val.length;
      }
      sheet.setColWidth(c, (maxLen + 3).toDouble());
    }

    excel.setDefaultSheet('Reunions');

    final encoded = excel.encode();

    print('Encoded bytes length: ${encoded?.length}');
    print('Encoded head (first 20 bytes): ${encoded?.take(20).toList()}');
    if (encoded == null) {
      throw StateError('Impossible de générer le fichier Excel.');
    }
    return encoded;
  }

  Future<File> saveToFile({
    required List<int> bytes,
    required String fileName,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  String _formatDate(DateTime date) => date.toIso8601String().substring(0, 10);
}
