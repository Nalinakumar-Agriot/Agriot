import 'package:flutter/material.dart';
import '../../../../../core/app_colors.dart';
import '../../model/agri_location_model.dart';

/// One agri location row — category badge, rating, contact details,
/// address, email/website/notes and phone/distance pills.
class AgriLocationCard extends StatelessWidget {
  final AgriLocation location;

  const AgriLocationCard({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(location.serviceClass);
    final bg = _categoryBg(location.serviceClass);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    location.serviceClass,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: color,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _RatingBadge(rating: location.serviceRating),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _ContactDetails(location: location)),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.phone_rounded,
                            size: 12,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            location.contactNumber,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF374151),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        border: Border.all(color: const Color(0xFFFED7AA)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${location.distanceKm} Km',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFEA580C),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  final String rating;

  const _RatingBadge({required this.rating});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFFEF3C7),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 12, color: Color(0xFFF59E0B)),
        const SizedBox(width: 2),
        Text(
          rating,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF92400E),
          ),
        ),
      ],
    ),
  );
}

class _ContactDetails extends StatelessWidget {
  final AgriLocation location;

  const _ContactDetails({required this.location});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        location.name,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF111827),
        ),
      ),
      if (location.contactPerson.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            location.designation.isNotEmpty
                ? '${location.contactPerson} (${location.designation})'
                : location.contactPerson,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ),
      const SizedBox(height: 4),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.location_on_outlined,
            size: 13,
            color: Color(0xFFEA580C),
          ),
          const SizedBox(width: 3),
          Expanded(
            child: Text(
              location.address,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
      if (location.email.isNotEmpty || location.website.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (location.email.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.mail_outline,
                      size: 11,
                      color: Color(0xFF0E7FB8),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      location.email,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF0E7FB8),
                      ),
                    ),
                  ],
                ),
              if (location.website.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.public,
                      size: 11,
                      color: Color(0xFF4338CA),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      location.website,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF4338CA),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      if (location.notes.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            location.notes,
            style: const TextStyle(
              fontSize: 10,
              fontStyle: FontStyle.italic,
              color: AppColors.disable,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
  );
}

Color _categoryColor(String category) {
  switch (category.toLowerCase()) {
    case 'agri office':
      return const Color(0xFF374151);
    case 'organic shop':
      return const Color(0xFF16A34A);
    case 'fertilizer shop':
      return const Color(0xFFEA580C);
    case 'seed shop':
      return const Color(0xFF7C3AED);
    case 'equipment dealer':
      return const Color(0xFF2563EB);
    default:
      return AppColors.textSecondary;
  }
}

Color _categoryBg(String category) {
  switch (category.toLowerCase()) {
    case 'agri office':
      return AppColors.border;
    case 'organic shop':
      return const Color(0xFFDCFCE7);
    case 'fertilizer shop':
      return const Color(0xFFFFF7ED);
    case 'seed shop':
      return const Color(0xFFF3E8FF);
    case 'equipment dealer':
      return const Color(0xFFEFF6FF);
    default:
      return const Color(0xFFF3F4F6);
  }
}
