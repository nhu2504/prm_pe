import 'package:flutter/material.dart';

const defaultAvatarPath = 'assets/default_avatar.jpg';

class AvatarImage extends StatelessWidget {
  const AvatarImage({
    super.key,
    this.avatar,
    this.radius = 24,
  });

  final String? avatar;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final value = avatar?.trim() ?? '';
    
    // Nếu rỗng hoặc là đường dẫn asset mặc định
    if (value.isEmpty || value == defaultAvatarPath) {
      return CircleAvatar(
        radius: radius,
        child: ClipOval(
          child: Image.asset(
            defaultAvatarPath,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
          ),
        ),
      );
    }

    // Nếu là link network (bắt đầu bằng http hoặc https)
    if (value.startsWith('http')) {
      return CircleAvatar(
        radius: radius,
        child: ClipOval(
          child: Image.network(
            value,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: SizedBox(
                  width: radius,
                  height: radius,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
          ),
        ),
      );
    }

    // Các trường hợp khác hiện icon person
    return _AvatarPlaceholder(radius: radius);
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.primaryContainer,
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        size: radius,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
