/*******************************************************************************
*
*  TITLE:       KDULOG.H
*
*  Common logging interface for KDU library.
*
*******************************************************************************/

#pragma once

typedef enum _KDU_LOG_LEVEL {
    KDU_LOG_INFO = 0,
    KDU_LOG_WARNING,
    KDU_LOG_ERROR,
    KDU_LOG_DEBUG
} KDU_LOG_LEVEL;

typedef void (*KDU_LOG_CALLBACK)(KDU_LOG_LEVEL level, const char* message);

#if defined(__cplusplus)
extern "C" {
#endif

//
// Register an optional runtime logger callback (NULL disables logging, default).
//
void KDUSetLogCallback(KDU_LOG_CALLBACK callback);

#if defined(__cplusplus)
}
#endif
