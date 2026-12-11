package codenameryuu.gallery.metadata.c2pa

import android.content.Context
import codenameryuu.gallery.model.ContentAddress

object C2paReading {
    fun getValidity(context: Context, contentAddress: ContentAddress): C2paValidity = C2paValidity.UNKNOWN

    fun getManifestJson(context: Context, contentAddress: ContentAddress): String? = null

    fun openResource(context: Context, contentAddress: ContentAddress, uri: String): ByteArray? = null
}
