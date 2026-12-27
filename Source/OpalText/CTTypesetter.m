/** <title>CTTypesetter</title>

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

#include <CoreText/CTTypesetter.h>

#import "CTLine-private.h"
// FIXME: use advanced layout engines if available
#import "OPSimpleLayoutEngine.h"
#import "CTRun-private.h"

#include <CoreText/CTParagraphStyle.h>
#include <CoreText/CTStringAttributes.h>
#include <CoreText/CTTextTab.h>
#include <math.h>

/* Where a tab at x ends: at the first tab stop after x of the paragraph
   style, or past the last one at the next multiple of its default tab
   interval, or of 28 points where it has none.  Every tab is set as a left
   tab. */
static CGFloat
OPNextTabStop(NSDictionary *attributes, CGFloat x)
{
  CTParagraphStyleRef style =
    [attributes objectForKey: (id)kCTParagraphStyleAttributeName];
  NSArray *stops = nil;
  CGFloat interval = 0;
  CGFloat next = 0;
  BOOL found = NO;
  NSUInteger i, count;

  CTParagraphStyleGetValueForSpecifier(style,
    kCTParagraphStyleSpecifierTabStops, sizeof(stops), &stops);
  CTParagraphStyleGetValueForSpecifier(style,
    kCTParagraphStyleSpecifierDefaultTabInterval, sizeof(interval),
    &interval);

  count = [stops count];
  for (i = 0; i < count; i++)
  {
    CGFloat location =
      CTTextTabGetLocation((CTTextTabRef)[stops objectAtIndex: i]);

    if (location > x && (!found || location < next))
    {
      next = location;
      found = YES;
    }
  }
  if (found)
  {
    return next;
  }

  if (interval <= 0)
  {
    interval = 28;
  }
  return (floor(x / interval) + 1) * interval;
}

/* Constants */

const CFStringRef kCTTypesetterOptionDisableBidiProcessing = @"kCTTypesetterOptionDisableBidiProcessing";
const CFStringRef kCTTypesetterOptionForcedEmbeddingLevel = @"kCTTypesetterOptionForcedEmbeddingLevel";

/* Classes */

/**
 * Typesetter
 */
@interface CTTypesetter : NSObject
{
  NSAttributedString *_as;
  NSDictionary *_options;
}

- (id)initWithAttributedString: (NSAttributedString*)string
                       options: (NSDictionary*)options;

- (CTLineRef)createLineWithRange: (CFRange)range;
- (CFIndex)suggestClusterBreakAtIndex: (CFIndex)start
                                width: (double)width;
- (CFIndex)suggestLineBreakAtIndex: (CFIndex)start
                             width: (double)width;

@end

@implementation CTTypesetter

- (id)initWithAttributedString: (NSAttributedString*)string
                       options: (NSDictionary*)options
{
  if ((self = [super init]))
  {
    _as = [string retain];
    _options = [options retain];
  }
  return self;
}

- (void) dealloc
{
  [_as release];
  [_options release];
  [super dealloc];
}

- (CTLineRef)createLineWithRange: (CFRange)range
{
  // FIXME: run the bidirectional algorithm if needed

  NSMutableArray *runs = [NSMutableArray array];
  OPSimpleLayoutEngine *engine = [[OPSimpleLayoutEngine new] autorelease];
  NSUInteger length = [_as length];
  NSUInteger location = range.location;
  NSUInteger limit;

  /* A range of no length means the whole of the string. */
  limit = (range.length == 0) ? length : range.location + range.length;
  if (limit > length)
  {
    limit = length;
  }

  /* One run for each stretch of the string with the same attributes. */
  while (location < limit)
  {
    NSRange effective;
    NSDictionary *attributes = [_as attributesAtIndex: location
				       effectiveRange: &effective];
    NSUInteger end = effective.location + effective.length;
    NSRange piece;
    CTRunRef run;

    if (end > limit)
    {
      end = limit;
    }
    if (end <= location)
    {
      /* Nothing was consumed, so stop rather than spin. */
      break;
    }

    piece = NSMakeRange(location, end - location);
    run = [engine layoutString: [[_as string] substringWithRange: piece]
		withAttributes: attributes];
    if (run != NULL)
    {
      [(CTRun *)run setStringLocation: location];
      [runs addObject: (id)run];
    }
    location = end;
  }

  /* A tab reaches to the next tab stop from where it starts. */
  {
    NSString *string = [_as string];
    NSUInteger r, count = [runs count];
    CGFloat x = 0;

    for (r = 0; r < count; r++)
    {
      CTRun *run = [runs objectAtIndex: r];
      CFIndex start = [run stringRange].location;
      CFIndex i, glyphs = [run glyphCount];

      for (i = 0; i < glyphs; i++)
      {
        if ([string characterAtIndex: start + i] == '\t')
        {
          [run setAdvanceWidth: OPNextTabStop([run attributes], x) - x
                       atIndex: i];
        }
        x += [run advances][i].width;
      }
    }
  }

  return [[CTLine alloc] initWithRuns: runs];
}
- (CFIndex)suggestClusterBreakAtIndex: (CFIndex)start
                                width: (double)width
{
  return 0;
}
- (CFIndex)suggestLineBreakAtIndex: (CFIndex)start
                             width: (double)width
{
  return 0;
}

@end

/* Functions */

CTTypesetterRef CTTypesetterCreateWithAttributedString(CFAttributedStringRef string)
{
  return [[CTTypesetter alloc] initWithAttributedString: string
                                                options: nil];
}

CTTypesetterRef CTTypesetterCreateWithAttributedStringAndOptions(
	CFAttributedStringRef string,
	CFDictionaryRef opts)
{
  return [[CTTypesetter alloc] initWithAttributedString: string
                                                options: opts];
}

CTLineRef CTTypesetterCreateLine(CTTypesetterRef ts, CFRange range)
{
  return [ts createLineWithRange: range];
}

CFIndex CTTypesetterSuggestClusterBreak(
	CTTypesetterRef ts,
	CFIndex start,
	double width)
{
  return [ts suggestClusterBreakAtIndex: start width: width];
}

CFIndex CTTypesetterSuggestLineBreak(
	CTTypesetterRef ts,
	CFIndex start,
	double width)
{
  return [ts suggestLineBreakAtIndex: start width: width];
}

CFTypeID CTTypesetterGetTypeID()
{
  return (CFTypeID)[CTTypesetter class];
}

CTTypesetterRef CTTypesetterCreateWithUniCharProviderAndOptions(
  CTUniCharProviderCallback provide,
  CTUniCharDisposeCallback dispose,
  void* refCon,
  CFDictionaryRef options)
{
  // FIXME: unimplemented
  return NULL;
}
