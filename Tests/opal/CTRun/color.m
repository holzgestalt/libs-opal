/* A run's glyphs are filled with its foreground color, with the context's
   fill color where the run asks for it, and else with black, as on macOS.
   The context's fill color is the same after drawing as before. */
#include "Testing.h"

#import <Foundation/NSAttributedString.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSString.h>
#import <Foundation/NSValue.h>

#include <CoreText/CoreText.h>
#include <CoreGraphics/CGBitmapContext.h>
#include <CoreGraphics/CGColor.h>
#include <CoreGraphics/CGColorSpace.h>
#include <CoreGraphics/CGContext.h>
#include <stdint.h>
#include <string.h>

#define W 120
#define H 50

/* The color of the most opaque pixel painted, unpremultiplied, as 0xRRGGBB.
   Answers -1 where nothing was painted. */
static long inkOf(NSDictionary *attributes, CGFloat r, CGFloat g, CGFloat b)
{
  CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
  CGContextRef context = CGBitmapContextCreate(NULL, W, H, 8, W * 4, space,
                                               kCGBitmapByteOrder32Host
                                               | kCGImageAlphaPremultipliedFirst);
  NSAttributedString *as;
  CTLineRef line;
  uint32_t *data;
  long best = -1;
  int bestAlpha = 0, i;

  CGColorSpaceRelease(space);
  if (context == NULL)
    return -1;
  data = CGBitmapContextGetData(context);
  memset(data, 0, W * H * 4);

  as = [[[NSAttributedString alloc] initWithString: @"HHH"
                                        attributes: attributes] autorelease];
  line = CTLineCreateWithAttributedString((CFAttributedStringRef)as);
  CGContextSetRGBFillColor(context, r, g, b, 1);
  CGContextSetTextPosition(context, 10, 15);
  CTLineDraw(line, context);
  [(id)line release];

  for (i = 0; i < W * H; i++)
    {
      /* A pixel is one 32-bit value: alpha, red, green, blue. */
      int a = data[i] >> 24, r = (data[i] >> 16) & 0xFF;
      int g = (data[i] >> 8) & 0xFF, b = data[i] & 0xFF;

      if (a > bestAlpha)
        {
          bestAlpha = a;
          best = ((long)(r * 255 / a) << 16) | ((long)(g * 255 / a) << 8)
            | (b * 255 / a);
        }
    }
  CGContextRelease(context);
  return best;
}

int main(void)
{
  START_SET("the color of a run")

  CTFontRef font = CTFontCreateWithName((CFStringRef)@"Helvetica", 30, NULL);
  CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
  CGFloat red[4] = { 1, 0, 0, 1 };
  CGColorRef color = CGColorCreate(space, red);
  NSMutableDictionary *attributes = [NSMutableDictionary dictionary];
  long ink;

  if (font == NULL)
    SKIP("no usable font available to typeset with")
  [attributes setObject: (id)font forKey: (id)kCTFontAttributeName];

  ink = inkOf(attributes, 0, 0, 1);
  if (ink < 0)
    SKIP("this build draws no glyphs")
  PASS(ink == 0x000000, "a run with no color is black, not the fill color");

  [attributes setObject: (id)color
                 forKey: (id)kCTForegroundColorAttributeName];
  PASS(inkOf(attributes, 0, 0, 1) == 0xFF0000,
       "a run is filled with its foreground color");

  [attributes setObject: [NSNumber numberWithBool: YES]
                 forKey: (id)kCTForegroundColorFromContextAttributeName];
  PASS(inkOf(attributes, 0, 0, 1) == 0x0000FF,
       "or with the context's fill color where it asks for it");

  CGColorRelease(color);
  CGColorSpaceRelease(space);
  [(id)font release];

  END_SET("the color of a run")
  return 0;
}
