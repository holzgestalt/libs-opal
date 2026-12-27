/* The typesetter keeps characters the font has no glyph for, gives each run
   the range of the line's characters it holds, and sets a tab to reach the
   next tab stop of its paragraph style. */
#include "Testing.h"

#import <Foundation/NSAttributedString.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSString.h>
#import <Foundation/NSArray.h>

#include <CoreText/CoreText.h>
#include <math.h>

static NSAttributedString *styled(NSString *text, CGFloat size,
                                  CTParagraphStyleRef style)
{
  CTFontRef font = CTFontCreateWithName((CFStringRef)@"Helvetica", size, NULL);
  NSMutableDictionary *attributes = [NSMutableDictionary dictionary];

  if (font == NULL)
    return nil;
  [attributes setObject: (id)font forKey: (id)kCTFontAttributeName];
  if (style != NULL)
    [attributes setObject: (id)style
                   forKey: (id)kCTParagraphStyleAttributeName];
  [(id)font release];
  return [[[NSAttributedString alloc] initWithString: text
                                          attributes: attributes]
           autorelease];
}

/* Where the glyph for the character at index starts. */
static CGFloat glyphX(CTLineRef line, CFIndex index)
{
  NSArray *runs = (NSArray *)CTLineGetGlyphRuns(line);
  NSUInteger i;

  for (i = 0; i < [runs count]; i++)
  {
    CTRunRef run = [runs objectAtIndex: i];
    CFRange range = CTRunGetStringRange(run);

    if (index >= range.location && index < range.location + range.length)
    {
      CGPoint p;

      CTRunGetPositions(run, CFRangeMake(index - range.location, 1), &p);
      return p.x;
    }
  }
  return -1;
}

int main(void)
{
  START_SET("tabs and string ranges")

  NSAttributedString *as = styled(@"a\tb", 12, NULL);
  NSAttributedString *missing;
  NSMutableAttributedString *mixed;
  CTParagraphStyleRef style;
  CTTextTabRef tab;
  NSArray *stops;
  CGFloat interval = 30;
  CTLineRef line;
  NSArray *runs;
  CFIndex indices[3];

  if (as == nil)
    SKIP("no usable font available to typeset with")

  line = CTLineCreateWithAttributedString((CFAttributedStringRef)as);
  PASS(CTLineGetGlyphCount(line) == 3, "a tab has a glyph");
  PASS(fabs(glyphX(line, 2) - 28) < 0.01,
       "and reaches the first default tab stop, 28 points in");
  [(id)line release];

  missing = [[[NSAttributedString alloc]
               initWithString: [NSString stringWithFormat: @"a%Cb", 0xE000]
                   attributes: [as attributesAtIndex: 0 effectiveRange: NULL]]
              autorelease];
  line = CTLineCreateWithAttributedString((CFAttributedStringRef)missing);
  PASS(CTLineGetGlyphCount(line) == 3,
       "a character with no glyph in the font keeps its run");
  [(id)line release];

  tab = CTTextTabCreate(kCTNaturalTextAlignment, 40, NULL);
  stops = [NSArray arrayWithObject: (id)tab];
  {
    CTParagraphStyleSetting settings[] = {
      { kCTParagraphStyleSpecifierTabStops, sizeof(CFArrayRef), &stops },
      { kCTParagraphStyleSpecifierDefaultTabInterval, sizeof(CGFloat),
        &interval }
    };
    style = CTParagraphStyleCreate(settings, 2);
  }
  line = CTLineCreateWithAttributedString(
    (CFAttributedStringRef)styled(@"a\tb\tc\td", 12, style));
  PASS(fabs(glyphX(line, 2) - 40) < 0.01, "a tab reaches the style's tab stop");
  PASS(fabs(glyphX(line, 4) - 60) < 0.01,
       "and past it the next multiple of the default tab interval");
  PASS(fabs(glyphX(line, 6) - 90) < 0.01, "and the one after that");
  [(id)line release];
  [(id)style release];
  [(id)tab release];

  mixed = [[[NSMutableAttributedString alloc] init] autorelease];
  [mixed appendAttributedString: styled(@"ab", 12, NULL)];
  [mixed appendAttributedString: styled(@"cde", 24, NULL)];
  line = CTLineCreateWithAttributedString((CFAttributedStringRef)mixed);
  runs = (NSArray *)CTLineGetGlyphRuns(line);
  PASS([runs count] == 2
       && CTRunGetStringRange([runs objectAtIndex: 0]).location == 0
       && CTRunGetStringRange([runs objectAtIndex: 0]).length == 2
       && CTRunGetStringRange([runs objectAtIndex: 1]).location == 2
       && CTRunGetStringRange([runs objectAtIndex: 1]).length == 3,
       "each run has the range of the line's characters it holds");
  CTRunGetStringIndices([runs objectAtIndex: 1], CFRangeMake(0, 3), indices);
  PASS(indices[0] == 2 && indices[1] == 3 && indices[2] == 4,
       "and the index of each glyph's character");
  [(id)line release];

  END_SET("tabs and string ranges")
  return 0;
}
