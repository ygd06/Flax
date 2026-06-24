import 'dart:io';
import 'dart:math';
import 'package:flax/constants.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;


class CompanyLogo extends StatelessWidget {
  const CompanyLogo({super.key, this.pressable = true, this.size = 0.125,  this.overlap = false, this.sizeFree = false});
  final bool sizeFree;
  final bool pressable;
  final bool overlap;
  final double size;
  @override
  Widget build(BuildContext context) {
    return Container(
        clipBehavior: overlap ? Clip.none : Clip.antiAlias,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child:Pressable(
          onTap: pressable
              ? () {
            openWebPage(companyWebsiteLink);
          }  : null,
          child:   Image.asset(width: sizeFree ? null : MediaQuery.sizeOf(context).width * size, height: sizeFree ? null : MediaQuery.sizeOf(context).width * size, fit: BoxFit.contain, "assets/images/app_logo.png"),)
    );
  }
}


class PDFRemoteViewer extends StatefulWidget {
  final String url;
  const PDFRemoteViewer({super.key, required this.url});

  @override
  State<PDFRemoteViewer> createState() => _PDFRemoteViewerState();
}

class _PDFRemoteViewerState extends State<PDFRemoteViewer> {
  String? localPath;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadPdf();
  }

  Future<void> loadPdf() async {
    try {
      final response = await http.get(Uri.parse(widget.url));
      final bytes = response.bodyBytes;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/temp_doc.pdf');
      await file.writeAsBytes(bytes, flush: true);
      if (mounted) {
        setState(() {
          localPath = file.path;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    if (localPath == null) {
      return const Center(child: Text("Failed to load PDF", style: TextStyle(color: Colors.white)));
    }
    return PDFView(
      filePath: localPath,
      enableSwipe: true,
      swipeHorizontal: false,
      autoSpacing: true,
      pageFling: true,
      backgroundColor: Colors.black,
      onError: (error) {
        print(error.toString());
      },
      onPageError: (page, error) {
        print('$page: ${error.toString()}');
      },
    );
  }
}

Widget profileAvatar(String uid, {double? radius, String? name}) {
  final double r = radius ?? 20;
  final String imageUrl = getProfilePicUrl(uid);

  return SizedBox(
    width: r * 2,
    height: r * 2,
    child: Image.network(
      imageUrl,
      fit: BoxFit.cover,

      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          return CircleAvatar(
            radius: r,
            backgroundImage: NetworkImage(imageUrl),
          );
        }
        return CircleAvatar(
          radius: r,
          backgroundColor: Colors.grey.shade300,
          child: name != null
              ? Text(name[0], style: TextStyle(fontSize: min((r / 1.5), 24)))
              : Icon(CupertinoIcons.person_solid, size: r, color: Colors.grey.shade600),
        );
      },

      errorBuilder: (context, error, stackTrace) => CircleAvatar(
        radius: r,
        backgroundColor: Colors.grey.shade300,
        child: name != null
            ? Text(name[0], style: TextStyle(fontSize: min((r / 1.5), 24)))
            : Icon(CupertinoIcons.person_solid, size: r, color: Colors.grey.shade600),
      ),
    ),
  );
}

Widget buildAssigneeAvatars(BuildContext context, List<String> assigneeIds) {
  if (assigneeIds.isEmpty) return const SizedBox();
  final int visibleCount = assigneeIds.length > 3 ? 3 : assigneeIds.length;
  final bool hasOverflow = assigneeIds.length > 3;

  return SizedBox(
    height: 28,
    width: ((hasOverflow ? 3 : visibleCount - 1) * 18.0) + 30.0,
    child: Stack(
      children: [
        ...List.generate(visibleCount, (index) {
          return Positioned(
            left: index * 18.0,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: profileAvatar(
                assigneeIds[index],
                radius: 12,
              ),
            ),
          );
        }),
        if (hasOverflow)
          Positioned(
            left: 3 * 18.0,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
                color: Colors.grey.shade200,
              ),
              child: CircleAvatar(
                radius: 12,
                backgroundColor: Colors.grey.shade200,
                child: Text(
                  "+${assigneeIds.length - 3}",
                  style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

