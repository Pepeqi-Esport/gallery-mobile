package codenameryuu.gallery.model.provider

import android.content.Context
import android.net.Uri
import codenameryuu.gallery.utils.UriUtils.isContentScheme

class EmbeddedMediaProvider : UnknownContentProvider() {
    override val reliableProviderMimeType: Boolean
        get() = true

    companion object {
        fun provides(context: Context, uri: Uri): Boolean {
            return uri.isContentScheme && uri.authority == "${context.applicationContext.packageName}.file_provider"
        }
    }
}