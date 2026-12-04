package codenameryuu.gallery.channel.streams.platformtodart

import codenameryuu.gallery.channel.streams.BaseStreamHandler
import codenameryuu.gallery.utils.LogUtils

class AnalysisStreamHandler : BaseStreamHandler() {
    fun notifyCompletion() = success(true)

    override val logTag = LOG_TAG

    companion object {
        private val LOG_TAG = LogUtils.createTag<AnalysisStreamHandler>()
        const val CHANNEL = "deckers.thibault/aves/analysis_events"
    }
}