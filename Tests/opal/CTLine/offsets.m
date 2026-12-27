/* A line reports the range of the characters it holds, the offset of the
   caret before each of them, and the character the caret at a position
   goes before. */
#include "Testing.h"

#import <Foundation/NSAttributedString.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSString.h>
#import <Foundation/NSArray.h>

#include <CoreText/CoreText.h>
#include <math.h>

static NSAttributedString *styled(NSString *text, CGFloat size)
{
  CTFontRef font = CTFontCreateWithName((CFStringRef)@"Helvetica", size, NULL);
  NSAttributedString *as;

  if (font == NULL)
    return nil;
  as = [[[NSAttributedString alloc]
          initWithString: text
              attributes: [NSDictionary dictionaryWithObject: (id)font
                                        forKey: (id)kCTFontAttributeName]]
         autorelease];
  [(id)font release];
  return as;
}

int main(void)
{
  START_SET("offsets and string indices")

  NSAttributedString *small = styled(@"ab", 12);
  NSAttributedString *big = styled(@"cde", 24);
  NSMutableAttributedString *mixed;
  CTLineRef line;
  NSArray *runs;
  CGPoint positions[3];
  CGSize advances[3];
  CGFloat secondary = -1, width, offset;
  CFRange range;

  if (small == nil || big == nil)
    SKIP("no usable font available to typeset with")

  mixed = [[[NSMutableAttributedString alloc] init] autorelease];
  [mixed appendAttributedString: small];
  [mixed appendAttributedString: big];
  line = CTLineCreateWithAttributedString((CFAttributedStringRef)mixed);
  runs = (NSArray *)CTLineGetGlyphRuns(line);
  CTRunGetPositions([runs objectAtIndex: 1], CFRangeMake(0, 3), positions);
  CTRunGetAdvances([runs objectAtIndex: 1], CFRangeMake(0, 3), advances);
  width = CTLineGetTypographicBounds(line, NULL, NULL, NULL);

  range = CTLineGetStringRange(line);
  PASS(range.location == 0 && range.length == 5,
       "the line holds all of the string's characters");

  PASS(CTLineGetOffsetForStringIndex(line, 0, NULL) == 0,
       "the caret before the first character is at the start");
  offset = CTLineGetOffsetForStringIndex(line, 3, &secondary);
  PASS(fabs(offset - positions[1].x) < 0.001,
       "the caret before a character is where its glyph starts");
  PASS(secondary == offset, "and its secondary offset is the same");
  PASS(fabs(CTLineGetOffsetForStringIndex(line, 5, NULL) - width) < 0.001,
       "the caret after the last character is at the end of the line");

  PASS(CTLineGetStringIndexForPosition(line, CGPointMake(-5, 0)) == 0,
       "a position before the line goes before the first character");
  PASS(CTLineGetStringIndexForPosition(line,
         CGPointMake(positions[1].x + advances[1].width / 4, 0)) == 3,
       "a position in the first half of a glyph goes before its character");
  PASS(CTLineGetStringIndexForPosition(line,
         CGPointMake(positions[1].x + advances[1].width * 3 / 4, 0)) == 4,
       "a position in its second half goes after it");
  PASS(CTLineGetStringIndexForPosition(line, CGPointMake(width + 10, 0)) == 5,
       "a position past the line goes after the last character");
  [(id)line release];

  END_SET("offsets and string indices")
  return 0;
}
