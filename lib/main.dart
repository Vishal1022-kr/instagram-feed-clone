import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeFeed(),
    );
  }
}

class HomeFeed extends StatefulWidget {
  const HomeFeed({super.key});

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> {
  final ScrollController _scrollController = ScrollController();
  List<PostWidget> posts = [
    const PostWidget(
      username: "john_doe",
      profileImage: "https://i.pravatar.cc/150?img=3",
      postImages: [
        "https://picsum.photos/500/500?random=1",
        "https://picsum.photos/500/500?random=2",
      ],
    ),
    const PostWidget(
      username: "flutter_dev",
      profileImage: "https://i.pravatar.cc/150?img=5",
      postImages: [
        "https://picsum.photos/500/500?random=3",
        "https://picsum.photos/500/500?random=4",
      ],
    ),
  ];
  void loadMorePosts() {
    setState(() {
      posts.add(
        PostWidget(
          username: "new_user",
          profileImage: "https://i.pravatar.cc/150?img=7",
          postImages: [
            "https://picsum.photos/500/500?random=${DateTime.now().millisecondsSinceEpoch}",
          ],
        ),
      );
    });
  }

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        isLoading = false;
      });
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        loadMorePosts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Instagram"),
        actions: const [
          Icon(Icons.favorite_border),
          SizedBox(width: 16),
          Icon(Icons.send),
          SizedBox(width: 16),
        ],
      ),

      body: isLoading
          ? ListView(
              controller: _scrollController,
              children: const [ShimmerPost(), ShimmerPost(), ShimmerPost()],
            )
          : ListView(
              controller: _scrollController,
              children: [
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: const [
                      StoryWidget(
                        username: "Your Story",
                        imageUrl: "https://i.pravatar.cc/150?img=1",
                      ),

                      StoryWidget(
                        username: "alex",
                        imageUrl: "https://i.pravatar.cc/150?img=2",
                      ),

                      StoryWidget(
                        username: "maria",
                        imageUrl: "https://i.pravatar.cc/150?img=4",
                      ),

                      StoryWidget(
                        username: "john",
                        imageUrl: "https://i.pravatar.cc/150?img=5",
                      ),

                      StoryWidget(
                        username: "emma",
                        imageUrl: "https://i.pravatar.cc/150?img=6",
                      ),
                    ],
                  ),
                ),

                const Divider(),
                ...posts,
              ],
            ),
    );
  }
}

class PostWidget extends StatefulWidget {
  final String username;
  final String profileImage;
  final List<String> postImages;

  const PostWidget({
    super.key,
    required this.username,
    required this.profileImage,
    required this.postImages,
  });

  @override
  State<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  bool isLiked = false;
  bool isSaved = false;
  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: CircleAvatar(
            backgroundImage: NetworkImage(widget.profileImage),
          ),
          title: Text(widget.username),
          trailing: const Icon(Icons.more_vert),
        ),

        SizedBox(
          height: 350,

          child: PageView.builder(
            itemCount: widget.postImages.length,

            onPageChanged: (index) {
              setState(() {
                currentPage = index;
              });
            },

            itemBuilder: (context, index) {
              return InteractiveViewer(
                child: CachedNetworkImage(
                  imageUrl: widget.postImages[index],
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const ShimmerPost(),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.postImages.length,
            (index) => Container(
              margin: const EdgeInsets.all(4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: currentPage == index ? Colors.blue : Colors.grey,
              ),
            ),
          ),
        ),

        Row(
          children: [
            IconButton(
              icon: Icon(
                isLiked ? Icons.favorite : Icons.favorite_border,
                color: isLiked ? Colors.red : Colors.black,
              ),
              onPressed: () {
                setState(() {
                  isLiked = !isLiked;
                });
              },
            ),

            IconButton(
              icon: const Icon(Icons.comment_outlined),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Comments feature not implemented yet"),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),

            IconButton(
              icon: const Icon(Icons.send),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Share feature not implemented yet"),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),

            const Spacer(),

            IconButton(
              icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
              onPressed: () {
                setState(() {
                  isSaved = !isSaved;
                });
              },
            ),
          ],
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            "Liked by user123 and others",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}

class StoryWidget extends StatelessWidget {
  final String username;
  final String imageUrl;

  const StoryWidget({
    super.key,
    required this.username,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          CircleAvatar(radius: 30, backgroundImage: NetworkImage(imageUrl)),

          const SizedBox(height: 6),

          Text(username, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class ShimmerPost extends StatelessWidget {
  const ShimmerPost({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,

      child: Column(
        children: [
          ListTile(
            leading: const CircleAvatar(radius: 20),
            title: Container(height: 10, color: Colors.white),
          ),

          Container(height: 300, color: Colors.white),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
