import 'package:equatable/equatable.dart';
import '../../domain/entities/banner_entity.dart';

/// Base class for all banner events.
abstract class BannerEvent extends Equatable {
  const BannerEvent();

  @override
  List<Object?> get props => [];
}

/// Loads all banners from cache or API.
class LoadBannersEvent extends BannerEvent {
  const LoadBannersEvent();
}

/// Refreshes banners from API, bypassing cache.
class RefreshBannersEvent extends BannerEvent {
  const RefreshBannersEvent();
}

/// Fetches a specific banner by ID.
class GetBannerEvent extends BannerEvent {
  final String id;

  const GetBannerEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Creates a new banner.
class AddBannerEvent extends BannerEvent {
  final BannerEntity banner;

  const AddBannerEvent({required this.banner});

  @override
  List<Object?> get props => [banner];
}

/// Updates an existing banner.
class UpdateBannerEvent extends BannerEvent {
  final BannerEntity banner;

  const UpdateBannerEvent({required this.banner});

  @override
  List<Object?> get props => [banner];
}

/// Deletes a banner by ID.
class DeleteBannerEvent extends BannerEvent {
  final String id;

  const DeleteBannerEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Sets banners directly in the bloc (used for data sharing).
class SetBannersEvent extends BannerEvent {
  final List<BannerEntity> banners;

  const SetBannersEvent(this.banners);

  @override
  List<Object?> get props => [banners];
}
