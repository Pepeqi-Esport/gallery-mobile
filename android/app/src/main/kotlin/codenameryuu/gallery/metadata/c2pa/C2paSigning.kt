package codenameryuu.gallery.metadata.c2pa

import android.content.Context
import android.os.Build
import androidx.annotation.RequiresApi
import codenameryuu.gallery.model.ContentAddress
import java.io.File

object C2paSigning {
    @RequiresApi(Build.VERSION_CODES.O)
    fun sign(
        context: Context,
        contentAddress: ContentAddress,
        title: String,
        actions: List<String>,
    ): File? = null
}
