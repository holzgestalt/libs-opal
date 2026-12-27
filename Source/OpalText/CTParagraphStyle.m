/** <title>CTParagraphStyle</title>

   <abstract>C Interface to text layout library</abstract>

   Copyright <copy>(C) 2010 Free Software Foundation, Inc.</copy>

   Author: Eric Wasylishen
   Date: Aug 2010

   This library is free software; you can redistribute it and/or
   modify it under the terms of the GNU Lesser General Public
   License as published by the Free Software Foundation; either
   version 2.1 of the License, or (at your option) any later version.
   
   This library is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
   Lesser General Public License for more details.
   
   You should have received a copy of the GNU Lesser General Public
   License along with this library; if not, write to the Free Software
   Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
   */

#include <CoreText/CTParagraphStyle.h>
#include <CoreText/CTTextTab.h>

#import <Foundation/NSArray.h>
#import <Foundation/NSObject.h>
#include <string.h>

/* The values of a paragraph style.  A setting it wasn't made with has the
   value macOS gives it: natural alignment, word wrapping, a natural writing
   direction, twelve left tab stops 28 points apart, and 0 for the rest. */
@interface CTParagraphStyle : NSObject
{
@public
  int _alignment;
  int _lineBreakMode;
  int _writingDirection;
  CGFloat _floats[kCTParagraphStyleSpecifierCount];
  NSArray *_tabStops;
}
@end

static NSArray *
OPDefaultTabStops(void)
{
  static NSArray *stops = nil;

  if (stops == nil)
  {
    id tabs[12];
    int i;

    for (i = 0; i < 12; i++)
    {
      tabs[i] = (id)CTTextTabCreate(kCTLeftTextAlignment, 28.0 * (i + 1),
                                    NULL);
    }
    stops = [[NSArray alloc] initWithObjects: tabs count: 12];
    for (i = 0; i < 12; i++)
    {
      [tabs[i] release];
    }
  }
  return stops;
}

static BOOL
OPIsFloatSpecifier(CTParagraphStyleSpecifier spec)
{
  switch (spec)
  {
    case kCTParagraphStyleSpecifierFirstLineHeadIndent:
    case kCTParagraphStyleSpecifierHeadIndent:
    case kCTParagraphStyleSpecifierTailIndent:
    case kCTParagraphStyleSpecifierDefaultTabInterval:
    case kCTParagraphStyleSpecifierLineHeightMultiple:
    case kCTParagraphStyleSpecifierMaximumLineHeight:
    case kCTParagraphStyleSpecifierMinimumLineHeight:
    case kCTParagraphStyleSpecifierLineSpacing:
    case kCTParagraphStyleSpecifierParagraphSpacing:
    case kCTParagraphStyleSpecifierParagraphSpacingBefore:
      return YES;
    default:
      return NO;
  }
}

/* An enumerated value given in one byte, as macOS declares them, or as an
   int, as here. */
static BOOL
OPReadEnum(const void *value, size_t size, int *result)
{
  if (size == sizeof(int8_t))
  {
    *result = *(const int8_t *)value;
    return YES;
  }
  if (size == sizeof(int))
  {
    memcpy(result, value, sizeof(int));
    return YES;
  }
  return NO;
}

static BOOL
OPWriteEnum(int value, size_t size, void *buffer)
{
  if (size == sizeof(int8_t))
  {
    *(int8_t *)buffer = (int8_t)value;
    return YES;
  }
  if (size == sizeof(int))
  {
    memcpy(buffer, &value, sizeof(int));
    return YES;
  }
  return NO;
}

@implementation CTParagraphStyle

- (id)initWithSettings: (const CTParagraphStyleSetting *)settings
                 count: (CFIndex)count
{
  CFIndex i;

  if ((self = [super init]) == nil)
  {
    return nil;
  }

  _alignment = kCTNaturalTextAlignment;
  _lineBreakMode = kCTLineBreakByWordWrapping;
  _writingDirection = kCTWritingDirectionNatural;
  _tabStops = [OPDefaultTabStops() retain];

  for (i = 0; i < count; i++)
  {
    const CTParagraphStyleSetting *setting = settings + i;

    if (setting->value == NULL)
    {
      continue;
    }
    if (OPIsFloatSpecifier(setting->spec))
    {
      if (setting->valueSize == sizeof(CGFloat))
      {
        memcpy(&_floats[setting->spec], setting->value, sizeof(CGFloat));
      }
      continue;
    }
    switch (setting->spec)
    {
      case kCTParagraphStyleSpecifierAlignment:
        OPReadEnum(setting->value, setting->valueSize, &_alignment);
        break;
      case kCTParagraphStyleSpecifierLineBreakMode:
        OPReadEnum(setting->value, setting->valueSize, &_lineBreakMode);
        break;
      case kCTParagraphStyleSpecifierBaseWritingDirection:
        OPReadEnum(setting->value, setting->valueSize, &_writingDirection);
        break;
      case kCTParagraphStyleSpecifierTabStops:
        if (setting->valueSize == sizeof(CFArrayRef))
        {
          NSArray *stops = *(NSArray * const *)setting->value;

          [_tabStops release];
          _tabStops = stops ? [stops copy] : [[NSArray alloc] init];
        }
        break;
      default:
        break;
    }
  }
  return self;
}

- (void)dealloc
{
  [_tabStops release];
  [super dealloc];
}

- (id)copyWithZone: (NSZone *)zone
{
  return [self retain];
}

- (BOOL)getValue: (CTParagraphStyleSpecifier)spec
            size: (size_t)size
          buffer: (void *)buffer
{
  if (buffer == NULL)
  {
    return NO;
  }
  if (OPIsFloatSpecifier(spec))
  {
    if (size != sizeof(CGFloat))
    {
      return NO;
    }
    memcpy(buffer, &_floats[spec], sizeof(CGFloat));
    return YES;
  }
  switch (spec)
  {
    case kCTParagraphStyleSpecifierAlignment:
      return OPWriteEnum(_alignment, size, buffer);
    case kCTParagraphStyleSpecifierLineBreakMode:
      return OPWriteEnum(_lineBreakMode, size, buffer);
    case kCTParagraphStyleSpecifierBaseWritingDirection:
      return OPWriteEnum(_writingDirection, size, buffer);
    case kCTParagraphStyleSpecifierTabStops:
      if (size != sizeof(CFArrayRef))
      {
        return NO;
      }
      *(NSArray **)buffer = _tabStops;
      return YES;
    default:
      return NO;
  }
}

@end

/* Functions */

CFTypeID CTParagraphStyleGetTypeID()
{
  return (CFTypeID)[CTParagraphStyle class];
}

CTParagraphStyleRef CTParagraphStyleCreate(
	const CTParagraphStyleSetting* settings,
	CFIndex settingCount)
{
  return [[CTParagraphStyle alloc] initWithSettings: settings
                                              count: settings ? settingCount
                                                              : 0];
}

CTParagraphStyleRef CTParagraphStyleCreateCopy(CTParagraphStyleRef paragraphStyle)
{
  if (paragraphStyle == nil)
  {
    return CTParagraphStyleCreate(NULL, 0);
  }
  return [paragraphStyle retain];
}

bool CTParagraphStyleGetValueForSpecifier(
	CTParagraphStyleRef paragraphStyle,
	CTParagraphStyleSpecifier spec,
	size_t valueBufferSize,
	void* valueBuffer)
{
  bool result;

  /* No style has the values of a style made with no settings. */
  if (paragraphStyle == nil)
  {
    CTParagraphStyle *style = CTParagraphStyleCreate(NULL, 0);

    result = [style getValue: spec size: valueBufferSize buffer: valueBuffer];
    [style release];
    return result;
  }
  return [paragraphStyle getValue: spec
                             size: valueBufferSize
                           buffer: valueBuffer];
}
