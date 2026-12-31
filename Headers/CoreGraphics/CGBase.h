/** <title>CGBase</title>

   <abstract>C Interface to graphics drawing library</abstract>

   Copyright <copy>(C) 2010 Free Software Foundation, Inc.</copy>

   Author: Eric Wasylishen
   Date: Jan 2010

   This library is free software; you can redistribute it and/or
   modify it under the terms of the GNU Lesser General Public
   License as published by the Free Software Foundation; either
   version 2.1 of the License, or (at your option) any later version.
   
   This library is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
   Lesser General Public License for more details.
   
   You should have received a copy of the GNU Lesser General Public
   License along with this library; if not, write to the Free Software
   Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
   */

#ifndef OPAL_CGBase_h
#define OPAL_CGBase_h

#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>

// for off_t
#include <sys/types.h>

// Import Foundation first in ObjC mode so CoreFoundation.h inline functions
// can resolve NSObject method signatures (-hash, -isEqual:, etc.)
#ifdef __OBJC__
#if __has_feature(modules)
// As a Clang module (Swift imports it so) only Foundation.h is in Foundation's
// module: NSObject.h alone would become part of this module as well.
#import <Foundation/Foundation.h>
#else
#import <Foundation/NSObject.h>
#endif
#endif

#import <CoreFoundation/CoreFoundation.h>

/* Fallback CF type stubs - only needed if libs-corebase is not installed.
   When libs-corebase is present, CoreFoundation.h already defines these. */
#ifndef __COREFOUNDATION_CFNUMBER_H__
/* libs-corebase not available, define stub types */
typedef const void * CFNumberRef;
typedef const void * CFSetRef;
typedef void * CFMutableSetRef;
typedef const void * CFDateRef;
typedef CFIndex CFComparisonResult;
typedef const void * CFCharacterSetRef;
typedef const void * CFAttributedStringRef;
typedef void * CFMutableAttributedStringRef;
typedef const void * CFErrorRef;
#endif

#ifndef CF_IMPLICIT_BRIDGING_ENABLED
#define CF_IMPLICIT_BRIDGING_ENABLED
#define CF_IMPLICIT_BRIDGING_DISABLED
#endif
#ifndef CF_ENUM
#define CF_ENUM(_type, _name) _type _name; enum
#define CF_OPTIONS(_type, _name) _type _name; enum
#endif

// Note: GNUstep Foundation defines CGFloat
#ifdef __OBJC__
#import <Foundation/Foundation.h>
#else

#ifndef CGFLOAT_DEFINED
#define CGFLOAT_DEFINED 1

#if INTPTR_MAX == INT64_MAX
#define CGFLOAT_TYPE double
#define CGFLOAT_IS_DOUBLE 1
#define CGFLOAT_MIN DBL_MIN
#define CGFLOAT_MAX DBL_MAX
#else
#define CGFLOAT_TYPE float
#define CGFLOAT_IS_DOUBLE 0
#define CGFLOAT_MIN FLT_MIN
#define CGFLOAT_MAX FLT_MAX
#endif
	
typedef CGFLOAT_TYPE CGFloat;
#endif // CGFLOAT_DEFINED

typedef uintptr_t NSUInteger;

typedef struct _NSRange NSRange;
struct _NSRange
{
  NSUInteger location;
  NSUInteger length;
};

#if defined(__has_include) && __has_include(<CoreFoundation/CFCGTypes.h>)
/* GNUstep Base's geometry, which Foundation's NSRect is: C and C++ code
 * must see the same structures as Objective-C, or a C++ function that takes
 * a CGRect gets another name in C++ than in Objective-C++.
 */
#include <CoreFoundation/CFCGTypes.h>
typedef struct CGPoint NSPoint;
typedef struct CGSize NSSize;
typedef struct CGRect NSRect;
#else
typedef struct _NSPoint NSPoint;
struct _NSPoint
{
  CGFloat x;
  CGFloat y;
};

typedef struct _NSSize NSSize;
struct _NSSize
{
  CGFloat width;
  CGFloat height;
};

typedef struct _NSRect NSRect;
struct _NSRect
{
  NSPoint origin;
  NSSize size;
};
#endif

typedef uint16_t unichar;
typedef NSUInteger NSStringEncoding;

#endif // __OBJC__

#ifndef MAX
#define MAX(a,b) ((a)>(b)?(a):(b))
#endif

#ifndef MIN
#define MIN(a,b) ((a)<(b)?(a):(b))
#endif

#endif /* OPAL_CGBase_h */

