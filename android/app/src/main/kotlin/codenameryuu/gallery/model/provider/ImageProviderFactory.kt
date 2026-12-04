package codenameryuu.gallery.model.provider

import android.content.ContentResolver
import android.content.Context
import android.net.Uri
import codenameryuu.gallery.storage.MediaStoreUriHelper
import java.util.Locale

object ImageProviderFactory {
    fun getProvider(context: Context, uri: Uri): ImageProvider? {
        return when (uri.scheme?.lowercase(Locale.ROOT)) {
            ContentResolver.SCHEME_CONTENT -> {
                if (MediaStoreUriHelper.isMediaStoreContentUri(uri)) {
                    MediaStoreImageProvider()
                } else if (EmbeddedMediaProvider.provides(context, uri)) {
                    EmbeddedMediaProvider()
                } else {
                    UnknownContentProvider()
                }
            }

            ContentResolver.SCHEME_FILE -> FileImageProvider()
            else -> null
        }
    }
}