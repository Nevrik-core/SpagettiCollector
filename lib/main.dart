import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:path/path.dart' as p;
import 'package:clipboard/clipboard.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

void main() {
  runApp(const CodeCollectorApp());
}

class CodeCollectorApp extends StatelessWidget {
  const CodeCollectorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Code Collector',
      home: CodeCollectorScreen(),
    );
  }
}

class CodeCollectorScreen extends StatefulWidget {
  const CodeCollectorScreen({super.key});

  @override
  State<CodeCollectorScreen> createState() => _CodeCollectorScreenState();
}

class _CodeCollectorScreenState extends State<CodeCollectorScreen> {
  final List<_CodeBlock> codeBlocks = [];
  bool dragging = false;
  final ItemScrollController _scrollController = ItemScrollController();

  final allowedExtensions = [
    '.dart',
    '.js',
    '.ts',
    '.py',
    '.cpp',
    '.cs',
    '.java',
    '.html',
    '.css',
    '.json',
    '.yaml',
    '.yml',
    '.txt',
  ];

  String? baseDir;

  void _scrollToLastBlock() {
    if (_scrollController.isAttached && codeBlocks.isNotEmpty) {
      _scrollController.scrollTo(
        index: codeBlocks.length - 1,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> collectFromPath(String path) async {
    final file = File(path);
    final isFile = await file.exists();

    if (baseDir == null) {
      baseDir = isFile ? p.dirname(path) : path;
    }

    if (isFile) {
      await _addFile(path);
    } else {
      final dir = Directory(path);
      final files = dir.listSync(recursive: true).whereType<File>().where(
            (f) =>
                allowedExtensions.contains(p.extension(f.path).toLowerCase()),
          );
      for (final f in files) {
        await _addFile(f.path);
      }
    }

    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToLastBlock());
  }

  Future<void> _addFile(String fullPath) async {
    final relativePath =
        (baseDir != null) ? p.relative(fullPath, from: baseDir!) : fullPath;

    final content = await File(fullPath).readAsString();

    final block = _CodeBlock(
      key: GlobalKey(),
      header: '// ---- $relativePath ----',
      content: content,
      fullPath: fullPath,
    );

    codeBlocks.add(block);
  }

  Future<void> _selectFolder() async {
    final dir = await getDirectoryPath();
    if (dir != null) {
      await collectFromPath(dir);
    }
  }

  Future<void> _selectFiles() async {
    final files = await openFiles(
      acceptedTypeGroups: [
        XTypeGroup(
          label: 'Code Files',
          extensions:
              allowedExtensions.map((e) => e.replaceFirst('.', '')).toList(),
        ),
      ],
    );

    for (final f in files) {
      await _addFile(f.path);
    }

    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToLastBlock());
  }

  Future<void> _copyToClipboard() async {
    final combined =
        codeBlocks.map((b) => '${b.header}\n${b.content}').join('\n\n');
    if (combined.trim().isEmpty) return;
    await FlutterClipboard.copy(combined);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spagetti Collector'),
        actions: [
          IconButton(icon: const Icon(Icons.folder), onPressed: _selectFolder),
          IconButton(
              icon: const Icon(Icons.insert_drive_file),
              onPressed: _selectFiles),
          IconButton(icon: const Icon(Icons.copy), onPressed: _copyToClipboard),
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              setState(() {
                codeBlocks.clear();
              });
            },
          ),
        ],
      ),
      body: DropTarget(
        onDragDone: (detail) async {
          for (final file in detail.files) {
            final path = file.path;
            if (path != null) {
              await collectFromPath(path);
            }
          }
          setState(() {});
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _scrollToLastBlock());
        },
        onDragEntered: (_) => setState(() => dragging = true),
        onDragExited: (_) => setState(() => dragging = false),
        child: Container(
          padding: const EdgeInsets.all(24),
          width: double.infinity,
          height: double.infinity,
          color: dragging ? Colors.blue.withOpacity(0.05) : Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: dragging ? Colors.blue : Colors.grey.shade400,
                width: 2,
              ),
              color: Colors.grey.withOpacity(0.02),
            ),
            padding: const EdgeInsets.all(24),
            child: codeBlocks.isEmpty
                ? const Center(
                    child: Text(
                      'Drop files or choose folder/files to extract code...',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  )
                : ScrollablePositionedList.builder(
                    itemScrollController: _scrollController,
                    itemCount: codeBlocks.length,
                    itemBuilder: (context, index) {
                      final block = codeBlocks[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(block.header,
                                style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue)),
                            const SizedBox(height: 8),
                            Text(block.content,
                                style:
                                    const TextStyle(fontFamily: 'monospace')),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _CodeBlock {
  final GlobalKey key;
  final String header;
  final String content;
  final String fullPath;

  _CodeBlock({
    required this.key,
    required this.header,
    required this.content,
    required this.fullPath,
  });
}
